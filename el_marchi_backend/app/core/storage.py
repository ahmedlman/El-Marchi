import os
from pathlib import Path

from app.core.config import settings

UPLOADS_DIR = settings.uploads_dir.expanduser().resolve()
PRODUCT_UPLOADS_DIR = UPLOADS_DIR / "products"
RENDER_UPLOADS_MOUNT = Path("/var/data")

UPLOADS_DIR.mkdir(parents=True, exist_ok=True)
PRODUCT_UPLOADS_DIR.mkdir(parents=True, exist_ok=True)


def has_durable_upload_storage() -> bool:
    if not os.getenv("RENDER_SERVICE_ID"):
        return True

    return os.path.ismount(str(RENDER_UPLOADS_MOUNT)) and (
        UPLOADS_DIR == RENDER_UPLOADS_MOUNT
        or RENDER_UPLOADS_MOUNT in UPLOADS_DIR.parents
    )
