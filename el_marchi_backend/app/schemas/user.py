import re

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator

from app.models.user import UserRole

PHONE_RE = re.compile(r"^\+?\d{8,15}$")


def normalize_phone(value: str | None) -> str | None:
    """Strip spaces/dashes and validate. Returns None for empty input."""
    if value is None:
        return None
    value = re.sub(r"[\s\-()]", "", value.strip())
    if not value:
        return None
    if not PHONE_RE.match(value):
        raise ValueError("Phone number must contain 8 to 15 digits (optional leading +)")
    return value


class RegisterIn(BaseModel):
    full_name: str = Field(min_length=2, max_length=120)
    email: EmailStr | None = None
    phone: str = Field(min_length=8, max_length=30)
    password: str = Field(min_length=8, max_length=72)
    role: UserRole = UserRole.CLIENT
    preferred_language: str = "ar"

    @field_validator("full_name")
    @classmethod
    def validate_full_name(cls, value: str) -> str:
        value = value.strip()
        if len(value) < 2:
            raise ValueError("Full name must contain at least 2 characters")
        return value

    @field_validator("email")
    @classmethod
    def lowercase_email(cls, value: str | None) -> str | None:
        return value.strip().lower() if value else None

    @field_validator("phone")
    @classmethod
    def validate_phone(cls, value: str) -> str:
        phone = normalize_phone(value)
        if phone is None:
            raise ValueError("Phone number is required")
        return phone

    @field_validator("role")
    @classmethod
    def validate_public_role(cls, value: UserRole) -> UserRole:
        if value not in (UserRole.CLIENT, UserRole.WHOLESALER):
            raise ValueError("Only client and wholesaler accounts can be registered")
        return value

    @field_validator("password")
    @classmethod
    def validate_password_bytes(cls, value: str) -> str:
        # bcrypt ignores/rejects anything past 72 bytes (Arabic chars use 2 bytes).
        if len(value.encode("utf-8")) > 72:
            raise ValueError("Password is too long (max 72 bytes)")
        return value

    @field_validator("preferred_language")
    @classmethod
    def validate_language(cls, value: str) -> str:
        if value not in ("ar", "fr"):
            raise ValueError("Language must be ar or fr")
        return value


class UserOut(BaseModel):
    id: int
    full_name: str
    email: EmailStr | None
    phone: str | None
    role: UserRole
    preferred_language: str
    is_active: bool

    model_config = ConfigDict(from_attributes=True)

class FirebaseLoginIn(BaseModel):
    id_token: str = Field(min_length=1)

class TokenOut(BaseModel):
    access_token: str
    token_type: str = "bearer"



class UserUpdateIn(BaseModel):
    """All fields optional: send only what changes."""

    full_name: str | None = Field(default=None, min_length=2, max_length=120)
    phone: str | None = Field(default=None, max_length=30)
    preferred_language: str | None = None
    # Changing the password requires the current one.
    current_password: str | None = None
    new_password: str | None = Field(default=None, min_length=8, max_length=72)

    @field_validator("full_name")
    @classmethod
    def strip_name(cls, value: str | None) -> str | None:
        return value.strip() if value else value

    @field_validator("phone")
    @classmethod
    def validate_phone(cls, value: str | None) -> str | None:
        return normalize_phone(value)

    @field_validator("preferred_language")
    @classmethod
    def validate_language(cls, value: str | None) -> str | None:
        if value is not None and value not in ("ar", "fr"):
            raise ValueError("Language must be ar or fr")
        return value

    @field_validator("new_password")
    @classmethod
    def validate_new_password_bytes(cls, value: str | None) -> str | None:
        if value is not None and len(value.encode("utf-8")) > 72:
            raise ValueError("Password is too long (max 72 bytes)")
        return value


class DeleteAccountIn(BaseModel):
    # Required for email/password accounts; Google-only accounts may omit it.
    password: str | None = None
