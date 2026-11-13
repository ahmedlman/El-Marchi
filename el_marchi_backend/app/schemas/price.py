from pydantic import BaseModel, ConfigDict, Field


class PriceCreate(BaseModel):
    product_name: str = Field(min_length=2, max_length=160)
    category: str = Field(min_length=2, max_length=80)
    city: str = Field(min_length=2, max_length=100)
    price: float = Field(gt=0, le=1_000_000, allow_inf_nan=False)
    unit: str = Field(default="kg", min_length=1, max_length=20)


class PriceOut(BaseModel):
    id: int
    product_name: str
    category: str
    city: str
    price: float
    unit: str

    model_config = ConfigDict(from_attributes=True)
