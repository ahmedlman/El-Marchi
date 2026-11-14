from fastapi import APIRouter, Depends, HTTPException
from fastapi.security import OAuth2PasswordRequestForm
from sqlalchemy import func
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session
import secrets

from firebase_admin import auth as firebase_auth
from firebase_admin.exceptions import FirebaseError
from app.api.deps import get_current_user
from app.core.security import (
    DUMMY_HASH,
    create_access_token,
    hash_password,
    verify_password,
)
from app.db.session import get_db
from app.models.user import User, UserRole
from app.core.config import settings
from app.schemas.user import (
    DeleteAccountIn,
    FirebaseLoginIn,
    UserUpdateIn,
    RegisterIn,
    TokenOut,
    UserOut,
)

router = APIRouter()


@router.post("/register", response_model=UserOut, status_code=201)
def register(payload: RegisterIn, db: Session = Depends(get_db)):
    # payload.email is already lower-cased by the schema.
    if db.query(User).filter(func.lower(User.email) == payload.email).first():
        raise HTTPException(status_code=409, detail="Email already registered")

    if payload.phone and db.query(User).filter(User.phone == payload.phone).first():
        raise HTTPException(status_code=409, detail="Phone already registered")

    role = UserRole(payload.role)
    if role == UserRole.ADMIN:
        invite = settings.admin_invite_code
        if not invite or not payload.admin_invite_code or not secrets.compare_digest(
            payload.admin_invite_code, invite
        ):
            raise HTTPException(status_code=403, detail="Invalid admin invite code")

    user = User(
        full_name=payload.full_name,
        email=payload.email,
        phone=payload.phone,
        password_hash=hash_password(payload.password),
        role=role,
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


@router.post("/login", response_model=TokenOut)
def login(
    form: OAuth2PasswordRequestForm = Depends(),
    db: Session = Depends(get_db),
):
    email = form.username.strip().lower()
    user = db.query(User).filter(func.lower(User.email) == email).first()

    # Always run one bcrypt check so response time doesn't reveal valid emails.
    password_ok = verify_password(
        form.password, user.password_hash if user else DUMMY_HASH
    )

    if not user or not password_ok:
        raise HTTPException(status_code=401, detail="Incorrect email or password")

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
    """Delete the account.

    Orders/products reference users.id, so the row is anonymized and
    deactivated instead of removed: personal data is erased, history stays valid.
    """
    if current_user.role == UserRole.SUPER_ADMIN:
        raise HTTPException(status_code=403, detail="Super admin cannot be deleted here")

    if not current_user.firebase_uid:
        if not payload.password or not verify_password(
            payload.password, current_user.password_hash
        ):
            raise HTTPException(status_code=403, detail="Password is incorrect")

    current_user.full_name = "Deleted user"
    current_user.email = f"deleted_{current_user.id}@deleted.invalid"
    current_user.phone = None
    current_user.firebase_uid = None
    current_user.password_hash = hash_password(secrets.token_urlsafe(32))
    current_user.is_active = False
    db.commit()
