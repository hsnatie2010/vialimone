from datetime import datetime
from typing import Literal

from pydantic import BaseModel, ConfigDict, Field, model_validator

Fulfillment = Literal["delivery", "pickup"]


class SizeOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    label: str
    price: float


class MenuItemOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    name: str
    description: str
    category: str
    base_price: float
    image_url: str
    is_available: bool
    sizes: list[SizeOut]


class OrderItemIn(BaseModel):
    menu_item_id: int
    size_id: int | None = None
    quantity: int = Field(gt=0, le=50)


class OrderItemOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    menu_item_id: int
    item_name: str
    size_label: str | None
    unit_price: float
    quantity: int
    line_total: float


class OrderIn(BaseModel):
    fulfillment: Fulfillment
    customer_name: str = Field(min_length=2, max_length=120)
    phone: str = Field(min_length=6, max_length=40)
    notes: str = ""
    items: list[OrderItemIn] = Field(min_length=1)

    address_line1: str | None = None
    address_line2: str | None = None
    city: str | None = None
    postal_code: str | None = None

    pickup_time: str | None = None

    @model_validator(mode="after")
    def check_fulfillment_fields(self) -> "OrderIn":
        if self.fulfillment == "delivery":
            if not (self.address_line1 and self.city):
                raise ValueError("delivery orders need address_line1 and city")
        elif not self.pickup_time:
            raise ValueError("pickup orders need pickup_time")
        return self


class OrderOut(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: int
    reference: str
    fulfillment: Fulfillment
    payment_method: str
    status: str
    customer_name: str
    phone: str
    notes: str
    address_line1: str | None
    address_line2: str | None
    city: str | None
    postal_code: str | None
    pickup_time: str | None
    subtotal: float
    delivery_fee: float
    total: float
    created_at: datetime
    items: list[OrderItemOut]
