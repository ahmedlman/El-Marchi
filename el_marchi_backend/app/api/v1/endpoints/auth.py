import logging
import secrets
from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import func, or_
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, selectinload

from app.api.deps import get_current_user
from app.core.security import (
    DUMMY_HASH,
    create_access_token,
    hash_password,
    verify_password,
)
from app.db.session import get_db
from app.models.user import User
from app.models.order import Order, OrderStatus
from app.models.product import Product
from app.schemas.user import (
    DeleteAccountIn,
    RegisterIn,
    TokenOut,
    UserOut,
    UserUpdateIn,
    normalize_phone,
)

router = APIRouter()
logger = logging.getLogger(__name__)


@router.post("/register", response_model=UserOut, status_code=201)
def register(payload: RegisterIn, db: Session = Depends(get_db)):
    if payload.email and db.query(User).filter(
        func.lower(User.email) == payload.email
    ).first():
        raise HTTPException(status_code=409, detail="Email already registered")

    if db.query(User).filter(User.phone == payload.phone).first():
        raise HTTPException(status_code=409, detail="Phone already registered")

    user = User(
        full_name=payload.full_name,
        email=payload.email,
        phone=payload.phone,
        password_hash=hash_password(payload.password),
        role=payload.role,
        is_active=True,
        preferred_language=payload.preferred_language,
    )

    try:
        db.add(user)
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        if payload.email and db.query(User).filter(
            func.lower(User.email) == payload.email
        ).first():
            raise HTTPException(status_code=409, detail="Email already registered")
        if db.query(User).filter(User.phone == payload.phone).first():
            raise HTTPException(status_code=409, detail="Phone already registered")
        logger.exception("User registration failed due to a database integrity error")
        raise HTTPException(
            status_code=500,
            detail="Registration could not be completed. Please try again.",
        )

    return user


@router.post("/login", response_model=TokenOut)
def login(
    form: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db),
):
    try:
        phone = normalize_phone(form.username)
    except ValueError:
        phone = None
    user = (
        db.query(User).filter(User.phone == phone).first()
        if phone
        else None
    )

    # Always run one bcrypt check so response time doesn't reveal valid phones.
    password_ok = verify_password(
        form.password, user.password_hash if user else DUMMY_HASH
    )

    if not user or not password_ok:
        raise HTTPException(status_code=401, detail="Incorrect phone number or password")

    if not user.is_active:
        raise HTTPException(status_code=403, detail="Account is disabled")

    return {
        "access_token": create_access_token(str(user.id)),
        "token_type": "bearer",
    }

@router.get("/me", response_model=UserOut)
def me(current_user: User = Depends(get_current_user)):
    return current_user



@router.patch("/me", response_model=UserOut)
def update_me(
    payload: UserUpdateIn,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    data = payload.model_dump(exclude_unset=True)

    if "phone" in data and data["phone"] and data["phone"] != current_user.phone:
        taken = db.query(User).filter(
            User.phone == data["phone"], User.id != current_user.id
        ).first()
        if taken:
            raise HTTPException(status_code=409, detail="Phone already registered")

    if data.get("new_password"):
        if not data.get("current_password") or not verify_password(
            data["current_password"], current_user.password_hash
        ):
            raise HTTPException(status_code=403, detail="Current password is incorrect")
        current_user.password_hash = hash_password(data["new_password"])

    for field in ("full_name", "phone", "preferred_language"):
        if field in data and (data[field] is not None or field == "phone"):
            setattr(current_user, field, data[field])

    try:
        db.commit()
        db.refresh(current_user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(status_code=409, detail="Phone already registered")
    return current_user


@router.delete("/me", status_code=204)
def delete_me(
    payload: DeleteAccountIn,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    """Anonymize the account, archive its orders, and restore reserved stock."""
    if not payload.password or not verify_password(
        payload.password, current_user.password_hash
    ):
        raise HTTPException(status_code=403, detail="Password is incorrect")

    orders = (
        db.query(Order)
        .options(selectinload(Order.items))
        .filter(
            or_(
                Order.buyer_id == current_user.id,
                Order.wholesaler_id == current_user.id,
            ),
            Order.is_archived.is_(False),
        )
        .with_for_update()
        .all()
    )

    restock_quantities: dict[int, Decimal] = {}
    restock_statuses = {
        OrderStatus.PENDING,
        OrderStatus.ACCEPTED,
        OrderStatus.PREPARING,
    }
    for order in orders:
        if order.status in restock_statuses:
            for item in order.items:
                restock_quantities[item.product_id] = (
                    restock_quantities.get(item.product_id, Decimal("0"))
                    + Decimal(item.quantity)
                )

        if order.buyer_id == current_user.id:
            order.buyer_id = None
            order.customer_name = "Deleted user"
            order.customer_phone = None
            order.delivery_address = None
            order.delivery_latitude = None
            order.delivery_longitude = None
            order.note = None

        order.is_archived = True

    if restock_quantities:
        products = (
            db.query(Product)
            .filter(Product.id.in_(sorted(restock_quantities)))
            .order_by(Product.id)
            .with_for_update()
            .all()
        )
        for product in products:
            product.available_quantity = (
                Decimal(product.available_quantity)
                + restock_quantities[product.id]
            )

    db.query(Product).filter(
        Product.wholesaler_id == current_user.id
    ).update({Product.is_active: False}, synchronize_session=False)

    current_user.full_name = "Deleted user"
    current_user.email = f"deleted_{current_user.id}@deleted.invalid"
    current_user.phone = None
    current_user.firebase_uid = None
    current_user.password_hash = hash_password(secrets.token_urlsafe(32))
    current_user.is_active = False
    try:
        db.commit()
    except Exception:
        db.rollback()
        raise
