from contextlib import asynccontextmanager

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

import app.models  # noqa: F401  (registers every table on Base.metadata)
from app.api.v1.api import api_router
from app.core.config import settings
from pathlib import Path
from fastapi.staticfiles import StaticFiles

API_VERSION = "1.0.0"
UPLOAD_DIR = Path(__file__).resolve().parent / "uploads"
UPLOAD_DIR.mkdir(parents=True, exist_ok=True)

@asynccontextmanager
async def lifespan(app: FastAPI):
    # Development bootstrap only. Use Alembic migrations in production.
    # Base.metadata.create_all(bind=engine)
    yield


app = FastAPI(
    title=settings.app_name,
    version=API_VERSION,
    description="Wholesale marketplace API for El Marchi.",
    lifespan=lifespan,
)
app.mount(
    "/uploads",
    StaticFiles(directory=str(UPLOAD_DIR)),
    name="uploads",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=settings.cors_origins,
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],

)

app.include_router(api_router, prefix="/api/v1")


@app.get("/", tags=["root"])
def root():
    return {
        "message": "Welcome to El Marchi API",
        "status": "running",
        "version": API_VERSION,
        "docs": "/docs",
    }


@app.get("/health", tags=["health"])
def health():
    return {"status": "ok", "service": "el-marchi-api"}
