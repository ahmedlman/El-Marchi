from collections import defaultdict
from datetime import datetime
from decimal import Decimal

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, select, text
from sqlalchemy.orm import Session, selectinload

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.order import Order, OrderItem, OrderStatus
from app.models.product import Product
from app.models.user import User, UserRole
from app.schemas.order import (
    GuestOrderCreate,
    OrderCreate,
    OrderDetailOut,
    OrderOut,
    OrderStatusUpdate,
)

router = APIRouter()

MONEY = Decimal("0.001")
MINIMUM_TOTAL = Decimal("10.100")
ADMIN_ROLES = (
    UserRole.ADMIN,
    UserRole.SUPER_ADMIN,
)

# =========================================================
# YEARLY ORDER NUMBER  (example: 26/00001)
# =========================================================

def generate_order_number(db: Session) -> tuple[str, int]:
    year = datetime.now().year

    result = db.execute(
        text(
            """
            INSERT INTO order_counters (year, last_number)
            VALUES (:year, 1)
            ON CONFLICT (year)
            DO UPDATE SET last_number = order_counters.last_number + 1
            RETURNING last_number
            """
        ),
        {"year": year},
    )
    number = result.scalar_one()
    return f"{year % 100:02d}/{number:05d}", year


# =========================================================
# SHARED CHECKOUT LOGIC
# =========================================================

def create_orders_for_cart(
    payload,
    db: Session,
    buyer_id: int | None,
    customer_name: str,
    customer_phone: str | None,
):
    """
    One order per wholesaler.
    Minimum cart total: 10.100 DT across all wholesalers.
    Stock and orders are committed in one transaction.
    """
    try:
        # 1. Aggregate quantities by product (3-decimal precision, like the DB).
        quantities: dict[int, Decimal] = defaultdict(Decimal)
        for item in payload.items:
            quantities[item.product_id] += Decimal(str(item.quantity))

        if not quantities:
            raise HTTPException(status_code=400, detail="Cart is empty")

        for product_id, qty in list(quantities.items()):
            qty = qty.quantize(MONEY)
            if qty <= 0:
                raise HTTPException(
                    status_code=400,
                    detail=f"Invalid quantity for product {product_id}",
                )
            quantities[product_id] = qty

        product_ids = sorted(quantities)

        # 2. Lock products (sorted -> no deadlocks) to prevent overselling.
        products = (
            db.query(Product)
            .filter(Product.id.in_(product_ids), Product.is_active.is_(True))
            .order_by(Product.id)
            .with_for_update()
            .all()
        )
        products_by_id = {p.id: p for p in products}

        # 3. All products must exist.
        for product_id in product_ids:
            if product_id not in products_by_id:
                raise HTTPException(
                    status_code=404,
                    detail=f"Product {product_id} not found or inactive",
                )

        # 4. Check stock and group by wholesaler.
        grouped: dict[int, list[tuple[Product, Decimal]]] = defaultdict(list)
        for product_id in product_ids:
            product = products_by_id[product_id]
            quantity = quantities[product_id]

            if Decimal(product.available_quantity) < quantity:
                raise HTTPException(
                    status_code=400,
                    detail=f"Insufficient stock for product {product_id}",
                )
            grouped[product.wholesaler_id].append((product, quantity))

        # 5. Cart total across all wholesalers.
        cart_total = sum(
            (
                Decimal(product.price_per_unit) * quantity
                for items in grouped.values()
                for product, quantity in items
            ),
            Decimal("0"),
        )
        if cart_total < MINIMUM_TOTAL:
            raise HTTPException(
                status_code=400, detail="Minimum order total is 10,100 DT."
            )

        # 6. Every seller must be an active WHOLESALER.
        wholesaler_ids = list(grouped)
        valid_ids = {
            w.id
            for w in db.query(User)
            .filter(
                User.id.in_(wholesaler_ids),
                User.role == UserRole.WHOLESALER,
                User.is_active.is_(True),
            )
            .all()
        }
        for wholesaler_id in wholesaler_ids:
            if wholesaler_id not in valid_ids:
                raise HTTPException(
                    status_code=400,
                    detail=f"Wholesaler {wholesaler_id} is unavailable",
                )

        # 7. One order per wholesaler.
        created_orders = []
        for wholesaler_id, items in grouped.items():
            total = sum(
                (Decimal(p.price_per_unit) * q for p, q in items), Decimal("0")
            ).quantize(MONEY)

            order_number, order_year = generate_order_number(db)

            order = Order(
                buyer_id=buyer_id,
                wholesaler_id=wholesaler_id,
                customer_name=customer_name,
                customer_phone=customer_phone,
                delivery_city=payload.delivery_city,
                delivery_address=payload.delivery_address,
                delivery_latitude=payload.delivery_latitude,
                delivery_longitude=payload.delivery_longitude,
                delivery_slot=payload.delivery_slot,
                note=payload.note,
                total_amount=total,
                status=OrderStatus.PENDING,
                order_number=order_number,
                order_year=order_year,
            )
            db.add(order)
            db.flush()

            # 8. Items + reserve stock.
            for product, quantity in items:
                unit_price = Decimal(product.price_per_unit)
                product.available_quantity = (
                    Decimal(product.available_quantity) - quantity
                )
                db.add(
                    OrderItem(
                        order_id=order.id,
                        product_id=product.id,
                        quantity=quantity,
                        unit_price=unit_price,
                        line_total=(unit_price * quantity).quantize(MONEY),
                    )
                )

            created_orders.append(order)

        # 9. Commit everything together.
        db.commit()
        for order in created_orders:
            db.refresh(order)

        return created_orders

    except Exception:
        db.rollback()
        raise


# =========================================================
# CHECKOUT
# =========================================================

@router.post("", response_model=list[OrderOut], status_code=status.HTTP_201_CREATED)
def create_order(
    payload: OrderCreate,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    if user.role not in (
    UserRole.CLIENT,
    UserRole.ADMIN,
    UserRole.SUPER_ADMIN,
):
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not allowed to place orders",
        )

    return create_orders_for_cart(
        payload=payload,
        db=db,
        buyer_id=user.id,
        customer_name=user.full_name,
        customer_phone=user.phone,
    )


@router.post("/guest", response_model=list[OrderOut], status_code=status.HTTP_201_CREATED)
def guest_checkout(payload: GuestOrderCreate, db: Session = Depends(get_db)):
    return create_orders_for_cart(
        payload=payload,
        db=db,
        buyer_id=None,
        customer_name=payload.full_name,
        customer_phone=payload.phone,
    )


# =========================================================
# LISTS  (fixed paths MUST stay above "/{order_id}")
# =========================================================

@router.get("/mine", response_model=list[OrderOut])
def my_orders(
    skip: int = Query(0, ge=0),
    before_id: int | None = Query(None, gt=0),
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    query = db.query(Order).filter(
        (Order.buyer_id == user.id) | (Order.wholesaler_id == user.id),
        Order.is_archived.is_(False),
    )
    if before_id is not None:
        query = query.filter(Order.id < before_id)
    return query.order_by(Order.id.desc()).offset(skip).limit(limit).all()


@router.get("/wholesaler", response_model=list[OrderDetailOut])
def wholesaler_orders(
    skip: int = Query(0, ge=0),
    before_id: int | None = Query(None, gt=0),
    limit: int = Query(50, ge=1, le=200),
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only wholesalers can access this endpoint",
        )

    query = (
        select(Order)
        .options(selectinload(Order.items).selectinload(OrderItem.product))
        .where(Order.wholesaler_id == user.id, Order.is_archived.is_(False))
    )
    if before_id is not None:
        query = query.where(Order.id < before_id)
    return db.scalars(
        query.order_by(Order.id.desc()).offset(skip).limit(limit)
    ).all()


@router.get("/wholesaler/statistics")
def wholesaler_statistics(
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    if user.role != UserRole.WHOLESALER:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="Only wholesalers can access these statistics",
        )

    status_counts = (
        db.query(Order.status, func.count(Order.id))
        .filter(Order.wholesaler_id == user.id, Order.is_archived.is_(False))
        .group_by(Order.status)
        .all()
    )
    counts = {order_status.name: count for order_status, count in status_counts}
    completed_sales = (
        db.query(func.coalesce(func.sum(Order.total_amount), 0))
        .filter(
            Order.wholesaler_id == user.id,
            Order.status == OrderStatus.COMPLETED,
            Order.is_archived.is_(False),
        )
        .scalar()
    )

    return {
        "total_orders": sum(counts.values()),
        "completed_sales": float(completed_sales or 0),
        "orders_by_status": {
            order_status.name: counts.get(order_status.name, 0)
            for order_status in OrderStatus
        },
    }


@router.get("/admin", response_model=list[OrderDetailOut])
def get_all_orders_admin(
    skip: int = Query(0, ge=0),
    before_id: int | None = Query(None, gt=0),
    limit: int = Query(50, ge=1, le=200),
    include_archived: bool = False,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    if current_user.role not in ADMIN_ROLES:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN, detail="Admin access required"
        )

    query = select(Order).options(
        selectinload(Order.items).selectinload(OrderItem.product)
    )
    if not include_archived:
        query = query.where(Order.is_archived.is_(False))
    if before_id is not None:
        query = query.where(Order.id < before_id)
    return db.scalars(
        query.order_by(Order.id.desc()).offset(skip).limit(limit)
    ).all()


# =========================================================
# UPDATE ORDER STATUS
# =========================================================

TRANSITIONS = {
    OrderStatus.PENDING: {OrderStatus.ACCEPTED, OrderStatus.REJECTED, OrderStatus.CANCELLED},
    OrderStatus.ACCEPTED: {OrderStatus.PREPARING, OrderStatus.CANCELLED},
    OrderStatus.PREPARING: {OrderStatus.COMPLETED, OrderStatus.CANCELLED},
}


@router.patch("/{order_id}/status", response_model=OrderOut)
def update_order_status(
    order_id: int,
    payload: OrderStatusUpdate,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    try:
        order = (
            db.query(Order)
            .options(selectinload(Order.items))
            .filter(Order.id == order_id, Order.is_archived.is_(False))
            .with_for_update()
            .first()
        )
        if not order:
            raise HTTPException(status_code=404, detail="Order not found")

        is_admin = user.role in ADMIN_ROLES

        is_wholesaler_owner = (
            user.role == UserRole.WHOLESALER
            and user.id == order.wholesaler_id
        )

        is_manager = is_admin or is_wholesaler_owner

        is_buyer = (
            order.buyer_id is not None
            and user.id == order.buyer_id
            and user.role == UserRole.CLIENT
        )

        if not is_manager and not is_buyer:
            raise HTTPException(status_code=403, detail="You cannot update this order")

        current_status = order.status
        new_status = payload.status

        # The buyer may only cancel an order that is still pending.
        if not is_manager and not (
            current_status == OrderStatus.PENDING
            and new_status == OrderStatus.CANCELLED
        ):
            raise HTTPException(
                status_code=403,
                detail="Buyers can only cancel pending orders",
            )

        if new_status not in TRANSITIONS.get(current_status, set()):
            raise HTTPException(
                status_code=400,
                detail=f"Cannot change status from {current_status.value} to {new_status.value}",
            )

        # Give stock back on rejection / cancellation (lock products in id order).
        if new_status in {OrderStatus.REJECTED, OrderStatus.CANCELLED}:
            item_ids = sorted({item.product_id for item in order.items})
            locked = {
                p.id: p
                for p in db.query(Product)
                .filter(Product.id.in_(item_ids))
                .order_by(Product.id)
                .with_for_update()
                .all()
            }
            for item in order.items:
                product = locked.get(item.product_id)
                if product:
                    product.available_quantity = (
                        Decimal(product.available_quantity) + Decimal(item.quantity)
                    )

        order.status = new_status
        db.commit()
        db.refresh(order)
        return order

    except Exception:
        db.rollback()
        raise


# =========================================================
# ORDER DETAILS
# =========================================================

@router.get("/{order_id}", response_model=OrderDetailOut)
def get_order_detail(
    order_id: int,
    db: Session = Depends(get_db),
    current_user: User = Depends(get_current_user),
):
    order = db.scalar(
        select(Order)
        .options(selectinload(Order.items).selectinload(OrderItem.product))
        .where(Order.id == order_id)
    )
    if not order:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Order not found")

    if order.is_archived and current_user.role not in ADMIN_ROLES:
        raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Order not found")

    allowed = (
    current_user.role in ADMIN_ROLES
    or (
        current_user.role == UserRole.CLIENT
        and order.buyer_id == current_user.id
    )
    or (
        current_user.role == UserRole.WHOLESALER
        and order.wholesaler_id == current_user.id
    )
)
    if not allowed:
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not allowed to view this order",
        )

    return order
