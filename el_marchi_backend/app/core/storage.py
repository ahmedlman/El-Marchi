from app.core.config import settings

UPLOADS_DIR = settings.uploads_dir.expanduser().resolve()
PRODUCT_UPLOADS_DIR = UPLOADS_DIR / "products"

UPLOADS_DIR.mkdir(parents=True, exist_ok=True)
PRODUCT_UPLOADS_DIR.mkdir(parents=True, exist_ok=True)
