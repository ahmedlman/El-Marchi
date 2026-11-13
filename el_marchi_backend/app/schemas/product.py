from pydantic import BaseModel, ConfigDict, Field


class ProductCreate(BaseModel):
    name: str = Field(min_length=2, max_length=160)
    category: str = Field(min_length=2, max_length=80)
    description: str | None = Field(default=None, max_length=2000)
    unit: str = Field(default="kg", min_length=1, max_length=20)
    price_per_unit: float = Field(gt=0, le=1_000_000, allow_inf_nan=False)
    available_quantity: float = Field(ge=0, le=100_000_000, allow_inf_nan=False)
    city: str = Field(min_length=2, max_length=100)
    image_url: str | None = Field(default=None, max_length=500)


class ProductUpdate(BaseModel):
    name: str | None = Field(default=None, min_length=2, max_length=160)
    category: str | None = Field(default=None, min_length=2, max_length=80)
    description: str | None = Field(default=None, max_length=2000)
    unit: str | None = Field(default=None, min_length=1, max_length=20)
    price_per_unit: float | None = Field(default=None, gt=0, le=1_000_000, allow_inf_nan=False)
    available_quantity: float | None = Field(default=None, ge=0, le=100_000_000, allow_inf_nan=False)
    city: str | None = Field(default=None, min_length=2, max_length=100)
    image_url: str | None = Field(default=None, max_length=500)


class ProductOut(BaseModel):
    id: int
    wholesaler_id: int
    name: str
    category: str
    description: str | None
    unit: str
    price_per_unit: float
    available_quantity: float
    city: str
    image_url: str | None
    is_active: bool

    model_config = ConfigDict(from_attributes=True)