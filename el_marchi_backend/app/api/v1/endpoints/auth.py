from fastapi import APIRouter, Depends, HTTPException, Query
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import func, or_
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session, selectinload
import secrets
from decimal import Decimal

from firebase_admin import auth as firebase_auth
from firebase_admin.exceptions import FirebaseError
from app.api.deps import get_current_user, require_roles
from app.core.security import (
    DUMMY_HASH,
    create_access_token,
    hash_password,
    verify_password,
)
from app.db.session import get_db
from app.models.user import User, UserRole
from app.models.order import Order, OrderStatus
from app.models.product import Product
from app.schemas.user import (
    DeleteAccountIn,
    FirebaseLoginIn,
    UserUpdateIn,
    RegisterIn,
    TokenOut,
    UserOut,
    normalize_phone,
)

router = APIRouter()
ADMIN_ROLES = (UserRole.ADMIN, UserRole.SUPER_ADMIN)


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
        is_active=payload.role == UserRole.CLIENT,
        preferred_language=payload.preferred_language,
    )

    try:
        db.add(user)
        db.commit()
        db.refresh(user)
    except IntegrityError:
        db.rollback()
        raise HTTPException(
            status_code=409, detail="Email or phone already registered"
        )

    return user


@router.get(
    "/admin/wholesalers/pending",
    response_model=list[UserOut],
)
def pending_wholesalers(
    before_id: int | None = Query(None, gt=0),
    limit: int = Query(50, ge=1, le=100),
    db: Session = Depends(get_db),
    _: User = Depends(require_roles(*ADMIN_ROLES)),
):
    query = (
        db.query(User)
        .filter(
            User.role == UserRole.WHOLESALER,
            User.is_active.is_(False),
        )
    )
    if before_id is not None:
        query = query.filter(User.id < before_id)
    return query.order_by(User.id.desc()).limit(limit).all()


@router.patch(
    "/admin/wholesalers/{user_id}/approve",
    response_model=UserOut,
)
def approve_wholesaler(
    user_id: int,
    db: Session = Depends(get_db),
    _: User = Depends(require_roles(*ADMIN_ROLES)),
):
    user = (
        db.query(User)
        .filter(User.id == user_id, User.role == UserRole.WHOLESALER)
        .with_for_update()
        .first()
    )
    if user is None:
        raise HTTPException(status_code=404, detail="Wholesaler not found")

    if not user.is_active:
        user.is_active = True
        db.commit()
        db.refresh(user)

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

    if not user.is_active and user.role == UserRole.WHOLESALER:
        raise HTTPException(
            status_code=403,
            detail="wholesaler_pending_approval",
        )

    if not user.is_active:
        raise HTTPException(status_code=403, detail="Account is disabled")

    return {
        "access_token": create_access_token(str(user.id)),
        "token_type": "bearer",
    }

@router.post("/firebase", response_model=TokenOut)
def firebase_login(
    payload: FirebaseLoginIn,
    db: Session = Depends(get_db),
):
    try:
        decoded_token = firebase_auth.verify_id_token(
            payload.id_token,
            check_revoked=True,
        )
    except (ValueError, FirebaseError):
        raise HTTPException(
            status_code=401,
            detail="Invalid or expired Firebase token",
        )

    # Accept Google sign-in only.
    firebase_claims = decoded_token.get("firebase", {})
    if firebase_claims.get("sign_in_provider") != "google.com":
        raise HTTPException(status_code=401, detail="Google sign-in required")

    if not decoded_token.get("email_verified"):
        raise HTTPException(status_code=403, detail="Email is not verified")

    firebase_uid = decoded_token.get("uid")
    email = decoded_token.get("email")

    if not firebase_uid or not email:
        raise HTTPException(status_code=401, detail="Incomplete Firebase account")

    email = email.strip().lower()

    # First, look up the Firebase UID.
    user = db.query(User).filter(
        User.firebase_uid == firebase_uid
    ).first()

    if user:
        if not user.is_active:
            raise HTTPException(status_code=403, detail="Account is disabled")

    else:
        # Link an existing account only when its email matches
        # the verified Google email. Preserve its existing role.
        user = db.query(User).filter(
            func.lower(User.email) == email
        ).first()

        if user:
            if not user.is_active:
                raise HTTPException(status_code=403, detail="Account is disabled")

            if user.firebase_uid and user.firebase_uid != firebase_uid:
                raise HTTPException(
                    status_code=409,
                    detail="This account is linked to another Google account",
                )

            user.firebase_uid = firebase_uid

        else:
            full_name = (decoded_token.get("name") or "Google User").strip()
            full_name = full_name[:120]

            user = User(
                full_name=full_name,
                email=email,
                firebase_uid=firebase_uid,
                password_hash=hash_password(secrets.token_urlsafe(32)),
                role=UserRole.CLIENT,
                preferred_language="ar",
            )
            db.add(user)

        try:
            db.commit()
            db.refresh(user)
        except IntegrityError:
            db.rollback()
            raise HTTPException(
                status_code=409,
                detail="Account already exists or is linked",
            )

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
    if current_user.role == UserRole.SUPER_ADMIN:
        raise HTTPException(status_code=403, detail="Super admin cannot be deleted here")

    if not current_user.firebase_uid:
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
