from pathlib import Path
from uuid import uuid4

from fastapi import (
    APIRouter,
    Body,
    Depends,
    File,
    HTTPException,
    Query,
    UploadFile,
)
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.product import Product
from app.models.user import User, UserRole
from app.schemas.product import ProductCreate, ProductOut, ProductUpdate
router = APIRouter()
UPLOAD_DIR = Path(__file__).resolve().parents[3] / "uploads" / "products"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

MAX_IMAGE_SIZE = 5 * 1024 * 1024  # 5 MB

ALLOWED_IMAGE_TYPES = {
    "image/jpeg": ".jpg",
    "image/png": ".png",
    "image/webp": ".webp",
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

@router.get("", response_model=list[ProductOut])
def list_products(
    city: str | None = Query(None, max_length=100),
    category: str | None = Query(None, max_length=80),
    q: str | None = Query(None, max_length=160),
    skip: int = Query(0, ge=0),
    limit: int = Query(20, ge=1, le=100),
    db: Session = Depends(get_db),
):
    query = db.query(Product).filter(Product.is_active.is_(True))

    # autoescape=True makes % and _ in user input match literally.
    if city:
        query = query.filter(Product.city.icontains(city, autoescape=True))
    if category:
        query = query.filter(Product.category.icontains(category, autoescape=True))
    if q:
        query = query.filter(Product.name.icontains(q, autoescape=True))

    return query.order_by(Product.id.desc()).offset(skip).limit(limit).all()

@router.get("/my", response_model=list[ProductOut])
def list_my_products(
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(
            status_code=403,
            detail="Only wholesalers can view their own products",
        )

    return (
        db.query(Product)
        .filter(Product.wholesaler_id == user.id)
        .order_by(Product.id.desc())
        .all()
    )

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
    user: User = Depends(get_current_user),
):
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(
            status_code=403,
            detail="Only wholesalers can upload product images",
        )

    extension = ALLOWED_IMAGE_TYPES.get(file.content_type)

    if not extension:
        raise HTTPException(
            status_code=400,
            detail="Only JPG, PNG and WEBP images are allowed",
        )

    # Read the image signature (first bytes).
    header = await file.read(12)

    if not is_valid_image(header, file.content_type):
        raise HTTPException(
            status_code=400,
            detail="Invalid image file",
        )

    filename = f"{uuid4().hex}{extension}"
    file_path = UPLOAD_DIR / filename
    total_size = len(header)

    try:
        with file_path.open("wb") as destination:
            destination.write(header)

            while chunk := await file.read(1024 * 1024):
                total_size += len(chunk)

                if total_size > MAX_IMAGE_SIZE:
                    raise HTTPException(
                        status_code=413,
                        detail="Image size must not exceed 5 MB",
                    )

                destination.write(chunk)

        return {
            "image_url": f"/uploads/products/{filename}",
            "filename": filename,
        }

    except Exception:
        file_path.unlink(missing_ok=True)
        raise

    finally:
        await file.close()
def _get_manageable_product(
    db: Session,
    product_id: int,
    user: User,
    verb: str,
) -> Product:
    if user.role not in (
        UserRole.WHOLESALER,
        UserRole.ADMIN,
        UserRole.SUPER_ADMIN,
    ):
        raise HTTPException(status_code=403, detail="Not authorized")

    product = (
        db.query(Product)
        .filter(Product.id == product_id, Product.is_active.is_(True))
        .with_for_update()
        .first()
    )

    if not product:
        raise HTTPException(status_code=404, detail="Product not found")

    if user.role == UserRole.WHOLESALER and product.wholesaler_id != user.id:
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

        for field, value in changes.items():
            if field != "description" and value is None:
                raise HTTPException(status_code=422, detail=f"{field} cannot be null")
            setattr(product, field, value)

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
