import os
import uuid
from contextlib import asynccontextmanager
from collections.abc import AsyncIterator

from fastapi import Depends, FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from sqlalchemy import select
from sqlalchemy.orm import Session, selectinload

from app.database import SessionLocal, engine, get_session
from app.models import Base, MenuItem, MenuItemSize, Order, OrderItem
from app.schemas import MenuItemOut, OrderIn, OrderOut
from app.seed import seed_menu

DELIVERY_FEE = float(os.getenv("DELIVERY_FEE", "3.00"))


@asynccontextmanager
async def lifespan(_: FastAPI) -> AsyncIterator[None]:
    Base.metadata.create_all(engine)
    with SessionLocal() as session:
        seed_menu(session)
    yield


app = FastAPI(title="Vialimone API", version="0.1.0", lifespan=lifespan)

app.add_middleware(
    CORSMiddleware,
    allow_origins=os.getenv("ALLOWED_ORIGINS", "*").split(","),
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/healthz")
def healthz() -> dict[str, str]:
    return {"status": "ok"}


@app.get("/api/menu", response_model=list[MenuItemOut])
def list_menu(
    category: str | None = None,
    session: Session = Depends(get_session),
) -> list[MenuItem]:
    statement = (
        select(MenuItem)
        .options(selectinload(MenuItem.sizes))
        .where(MenuItem.is_available.is_(True))
        .order_by(MenuItem.sort_order, MenuItem.id)
    )
    if category:
        statement = statement.where(MenuItem.category == category)
    return list(session.scalars(statement))


@app.get("/api/menu/{item_id}", response_model=MenuItemOut)
def get_menu_item(item_id: int, session: Session = Depends(get_session)) -> MenuItem:
    item = session.get(MenuItem, item_id, options=[selectinload(MenuItem.sizes)])
    if item is None:
        raise HTTPException(status_code=404, detail="Menu item not found")
    return item


@app.post("/api/orders", response_model=OrderOut, status_code=201)
def create_order(payload: OrderIn, session: Session = Depends(get_session)) -> Order:
    order_items: list[OrderItem] = []
    subtotal = 0.0

    for line in payload.items:
        item = session.get(MenuItem, line.menu_item_id)
        if item is None or not item.is_available:
            raise HTTPException(
                status_code=400,
                detail=f"Menu item {line.menu_item_id} is unavailable",
            )

        size: MenuItemSize | None = None
        if line.size_id is not None:
            size = session.get(MenuItemSize, line.size_id)
            if size is None or size.menu_item_id != item.id:
                raise HTTPException(
                    status_code=400,
                    detail=f"Size {line.size_id} does not belong to {item.name}",
                )

        unit_price = float(size.price if size else item.base_price)
        line_total = round(unit_price * line.quantity, 2)
        subtotal += line_total

        order_items.append(
            OrderItem(
                menu_item_id=item.id,
                size_id=size.id if size else None,
                item_name=item.name,
                size_label=size.label if size else None,
                unit_price=unit_price,
                quantity=line.quantity,
                line_total=line_total,
            )
        )

    subtotal = round(subtotal, 2)
    delivery_fee = DELIVERY_FEE if payload.fulfillment == "delivery" else 0.0

    order = Order(
        reference=f"VL-{uuid.uuid4().hex[:8].upper()}",
        fulfillment=payload.fulfillment,
        payment_method="cod",
        status="received",
        customer_name=payload.customer_name.strip(),
        phone=payload.phone.strip(),
        notes=payload.notes.strip(),
        address_line1=payload.address_line1,
        address_line2=payload.address_line2,
        city=payload.city,
        postal_code=payload.postal_code,
        pickup_time=payload.pickup_time,
        subtotal=subtotal,
        delivery_fee=delivery_fee,
        total=round(subtotal + delivery_fee, 2),
        items=order_items,
    )

    session.add(order)
    session.commit()
    session.refresh(order)
    return order


@app.get("/api/orders/{reference}", response_model=OrderOut)
def get_order(reference: str, session: Session = Depends(get_session)) -> Order:
    order = session.scalar(
        select(Order)
        .options(selectinload(Order.items))
        .where(Order.reference == reference)
    )
    if order is None:
        raise HTTPException(status_code=404, detail="Order not found")
    return order
