import logging
from pathlib import Path

from pydantic import field_validator
from pydantic_settings import BaseSettings, SettingsConfigDict

logger = logging.getLogger(__name__)


class Settings(BaseSettings):
    app_name: str = "El Marchi API"

    database_url: str

    jwt_secret: str
    jwt_algorithm: str = "HS256"
    access_token_minutes: int = 1440
    # firebase_project_id is used to verify the Firebase ID token in the backend.
    firebase_project_id: str = "el-marchi-a182c"
    firebase_service_account_json_base64: str | None = None
    # Required to self-register as ADMIN. Leave unset to disable admin sign-up.
    admin_invite_code: str | None = None
    uploads_dir: Path = Path(__file__).resolve().parents[1] / "uploads"

    # In .env use JSON:  CORS_ORIGINS=["http://localhost:3000"]
    cors_origins: list[str] = []

    model_config = SettingsConfigDict(
        env_file=".env",
        extra="ignore",
    )

    @field_validator("jwt_secret")
    @classmethod
    def warn_weak_secret(cls, value: str) -> str:
        if len(value) < 32:
            logger.warning(
                "JWT_SECRET is shorter than 32 characters. Generate a strong one: "
                "python -c \"import secrets; print(secrets.token_urlsafe(48))\""
            )
        return value


settings = Settings()
