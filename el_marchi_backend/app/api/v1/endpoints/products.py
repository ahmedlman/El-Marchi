from urllib.parse import urlparse
from uuid import uuid4

from fastapi import (
    APIRouter,
    Body,
    Depends,
    File,
    HTTPException,
    Query,
    Response,
    UploadFile,
)
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.product import Product
from app.models.product_image import ProductImage
from app.models.user import User, UserRole
from app.schemas.product import ProductCreate, ProductOut, ProductUpdate

router = APIRouter()

MAX_IMAGE_SIZE = 5 * 1024 * 1024  # 5 MB

ALLOWED_IMAGE_TYPES = {
    "image/jpeg",
    "image/png",
    "image/webp",
}


def is_valid_image(data: bytes, content_type: str) -> bool:
    if content_type == "image/jpeg":
        return data.startswith(b"\xff\xd8\xff")

    if content_type == "image/png":
        return data.startswith(b"\x89PNG\r\n\x1a\n")

    if content_type == "image/webp":
        return (
            len(data) >= 12
            and data[:4] == b"RIFF"
            and data[8:12] == b"WEBP"
        )

    return False


def _image_id_from_url(image_url: str | None) -> str | None:
    if not image_url:
        return None

    image_path = urlparse(image_url).path
    image_prefix = "/api/v1/products/images/"
    if not image_path.startswith(image_prefix):
        return None

    image_id = image_path.removeprefix(image_prefix)
    if len(image_id) != 32 or any(
        char not in "0123456789abcdef" for char in image_id
    ):
        raise HTTPException(status_code=400, detail="Invalid product image URL")
    return image_id


def _attach_uploaded_image(
    db: Session,
    image_url: str | None,
    product: Product,
    user: User,
) -> str | None:
    image_id = _image_id_from_url(image_url)
    if image_id is None:
        return None

    image = db.query(ProductImage).filter(ProductImage.id == image_id).first()
    if not image:
        raise HTTPException(status_code=404, detail="Uploaded product image not found")
    if image.owner_id != user.id:
        raise HTTPException(status_code=403, detail="Not authorized to use this image")
    if image.product_id not in (None, product.id):
        raise HTTPException(status_code=409, detail="This image is already in use")

    image.product_id = product.id
    return image_id


def _delete_replaced_image(
    db: Session,
    image_url: str | None,
    product_id: int,
    replacement_image_id: str | None,
) -> None:
    old_image_id = _image_id_from_url(image_url)
    if old_image_id is None or old_image_id == replacement_image_id:
        return

    old_image = (
        db.query(ProductImage)
        .filter(
            ProductImage.id == old_image_id,
            ProductImage.product_id == product_id,
        )
        .first()
    )
    if old_image:
        db.delete(old_image)


@router.get("", response_model=list[ProductOut])
def list_products(
    city: str | None = Query(None, max_length=100),
    category: str | None = Query(None, max_length=80),
    q: str | None = Query(None, max_length=160),
    skip: int = Query(0, ge=0),
    before_id: int | None = Query(None, gt=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    query = db.query(Product).filter(Product.is_active.is_(True))

    # autoescape=True makes % and _ in user input match literally.
    if city:
        city_filter = city.strip().lower()
        if city_filter:
            if len(city_filter) < 3:
                query = query.filter(
                    func.lower(Product.city).startswith(city_filter, autoescape=True)
                )
            else:
                query = query.filter(
                    Product.city.icontains(city_filter, autoescape=True)
                )
    if category:
        category_values = {
            "vegetables": ("vegetables", "legumes"),
            "fruits": ("fruits",),
            "food": ("food", "epicerie"),
            "other": ("other",),
        }.get(category.lower(), (category.lower(),))
        query = query.filter(func.lower(Product.category).in_(category_values))
    if q:
        search_term = q.strip().lower()
        if search_term:
            if len(search_term) < 3:
                query = query.filter(
                    func.lower(Product.name).startswith(
                        search_term, autoescape=True
                    )
                )
            else:
                query = query.filter(
                    Product.name.icontains(search_term, autoescape=True)
                )
    if before_id is not None:
        query = query.filter(Product.id < before_id)

    return query.order_by(Product.id.desc()).offset(skip).limit(limit).all()


@router.get("/images/{image_id}")
def get_product_image(
    image_id: str,
    db: Session = Depends(get_db),
):
    image = (
        db.query(ProductImage)
        .filter(ProductImage.id == image_id, ProductImage.product_id.is_not(None))
        .first()
    )
    if not image:
        raise HTTPException(status_code=404, detail="Product image not found")

    return Response(
        content=image.data,
        media_type=image.content_type,
        headers={"Cache-Control": "public, max-age=86400"},
    )


@router.get("/my", response_model=list[ProductOut])
def list_my_products(
    skip: int = Query(0, ge=0),
    before_id: int | None = Query(None, gt=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(
            status_code=403,
            detail="Only wholesalers can view their own products",
        )

    query = db.query(Product).filter(Product.wholesaler_id == user.id)
    if before_id is not None:
        query = query.filter(Product.id < before_id)
    return query.order_by(Product.id.desc()).offset(skip).limit(limit).all()

@router.post("", response_model=ProductOut, status_code=201)
def create_product(
    payload: ProductCreate,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(status_code=403, detail="Only wholesalers can publish products")

    product = Product(**payload.model_dump(), wholesaler_id=user.id)

    try:
        db.add(product)
        db.flush()
        _attach_uploaded_image(db, product.image_url, product, user)
        db.commit()
        db.refresh(product)
    except Exception:
        db.rollback()
        raise

    return product


@router.post("/bulk", response_model=list[ProductOut], status_code=201)
def create_products_bulk(
    payload: list[ProductCreate] = Body(..., min_length=1, max_length=100),
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(status_code=403, detail="Only wholesalers can publish products")

    products = [Product(**item.model_dump(), wholesaler_id=user.id) for item in payload]

    try:
        db.add_all(products)
        db.flush()
        for product in products:
            _attach_uploaded_image(db, product.image_url, product, user)
        db.commit()
        for product in products:
            db.refresh(product)
    except Exception:
        db.rollback()
        raise

    return products
@router.post("/upload-image")
async def upload_product_image(
    file: UploadFile = File(...),
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    try:
        if user.role != UserRole.WHOLESALER:
            raise HTTPException(
                status_code=403,
                detail="Only wholesalers can upload product images",
            )

        if file.content_type not in ALLOWED_IMAGE_TYPES:
            raise HTTPException(
                status_code=400,
                detail="Only JPG, PNG and WEBP images are allowed",
            )

        header = await file.read(12)
        if not is_valid_image(header, file.content_type):
            raise HTTPException(status_code=400, detail="Invalid image file")

        image_data = bytearray(header)
        while chunk := await file.read(1024 * 1024):
            image_data.extend(chunk)
            if len(image_data) > MAX_IMAGE_SIZE:
                raise HTTPException(
                    status_code=413,
                    detail="Image size must not exceed 5 MB",
                )

        image_id = uuid4().hex
        image = ProductImage(
            id=image_id,
            owner_id=user.id,
            content_type=file.content_type,
            data=bytes(image_data),
        )
        db.add(image)
        db.commit()
        return {
            "image_url": f"/api/v1/products/images/{image_id}",
            "filename": image_id,
        }
    except Exception:
        db.rollback()
        raise
    finally:
        await file.close()


def _get_manageable_product(
    db: Session,
    product_id: int,
    user: User,
    verb: str,
) -> Product:
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(status_code=403, detail="Not authorized")

    product = (
        db.query(Product)
        .filter(Product.id == product_id, Product.is_active.is_(True))
        .with_for_update()
        .first()
    )

    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    if product.wholesaler_id != user.id:
        raise HTTPException(
            status_code=403,
            detail=f"You can only {verb} your own products",
        )

    return product


@router.patch("/{product_id}", response_model=ProductOut)
def update_product(
    product_id: int,
    payload: ProductUpdate,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    try:
        product = _get_manageable_product(db, product_id, user, "update")

        changes = payload.model_dump(exclude_unset=True)
        if not changes:
            raise HTTPException(status_code=400, detail="No changes provided")

        previous_image_url = product.image_url
        for field, value in changes.items():
            if field != "description" and value is None:
                raise HTTPException(status_code=422, detail=f"{field} cannot be null")
            setattr(product, field, value)

        if "image_url" in changes:
            replacement_image_id = _image_id_from_url(product.image_url)
            _delete_replaced_image(
                db, previous_image_url, product.id, replacement_image_id
            )
            db.flush()
            _attach_uploaded_image(db, product.image_url, product, user)

        db.commit()
        db.refresh(product)
        return product
    except Exception:
        db.rollback()
        raise


@router.delete("/{product_id}")
def delete_product(
    product_id: int,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    try:
        product = _get_manageable_product(db, product_id, user, "delete")
        product.is_active = False
        db.commit()
        return {"message": "Product deleted successfully", "product_id": product.id}
    except Exception:
        db.rollback()
        raise
