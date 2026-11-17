from pydantic import BaseModel, ConfigDict, Field, field_validator

from app.models.order import OrderStatus


class OrderItemIn(BaseModel):
    product_id: int = Field(gt=0)
    quantity: float = Field(gt=0, le=1_000_000, allow_inf_nan=False)


def _strip_required(value: str) -> str:
    value = value.strip()
    if not value:
        raise ValueError("This field cannot be empty")
    return value


# Registered client checkout
class OrderCreate(BaseModel):
    delivery_city: str = Field(min_length=2, max_length=100)
    delivery_address: str = Field(min_length=5, max_length=500)
    delivery_latitude: float | None = Field(default=None, ge=-90, le=90)
    delivery_longitude: float | None = Field(default=None, ge=-180, le=180)
    delivery_slot: str = Field(min_length=2, max_length=100)
    note: str | None = Field(default=None, max_length=1000)
    items: list[OrderItemIn] = Field(min_length=1, max_length=100)

    @field_validator("delivery_city", "delivery_address", "delivery_slot")
    @classmethod
    def strip_text(cls, value: str) -> str:
        return _strip_required(value)


class OrderStatusUpdate(BaseModel):
    status: OrderStatus


class OrderItemOut(BaseModel):
    id: int
    product_id: int
    product_name: str | None = None
    unit: str | None = None
    quantity: float
    unit_price: float
    line_total: float

    model_config = ConfigDict(from_attributes=True)


class OrderOut(BaseModel):
    id: int
    buyer_id: int | None
    wholesaler_id: int
    customer_name: str | None
    customer_phone: str | None
    status: OrderStatus
    is_archived: bool
    total_amount: float
    delivery_city: str
    delivery_address: str | None
    delivery_latitude: float | None
    delivery_longitude: float | None
    delivery_slot: str | None
    note: str | None
    order_number: str | None
    order_year: int | None

    model_config = ConfigDict(from_attributes=True)


class OrderDetailOut(OrderOut):
    items: list[OrderItemOut] = Field(default_factory=list)
