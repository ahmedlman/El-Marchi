from fastapi import APIRouter, Depends, Query
from sqlalchemy import func
from sqlalchemy.orm import Session

from app.api.deps import get_current_user
from app.db.session import get_db
from app.models.price_observation import PriceObservation
from app.models.user import User
from app.schemas.price import PriceCreate, PriceOut

router = APIRouter()


def _filters(city: str, category: str):
    # icontains(autoescape=True) treats % and _ in user input literally.
    return (
        PriceObservation.city.icontains(city, autoescape=True),
        PriceObservation.category.icontains(category, autoescape=True),
    )


@router.post("", response_model=PriceOut, status_code=201)
def add_price(
    payload: PriceCreate,
    db: Session = Depends(get_db),
    user: User = Depends(get_current_user),
):
    row = PriceObservation(**payload.model_dump(), source_user_id=user.id)
    try:
        db.add(row)
        db.commit()
        db.refresh(row)
    except Exception:
        db.rollback()
        raise
    return row


@router.get("", response_model=list[PriceOut])
def list_prices(
    city: str = Query(min_length=1, max_length=100),
    category: str = Query(min_length=1, max_length=80),
    limit: int = Query(100, ge=1, le=100),
    db: Session = Depends(get_db),
):
    return (
        db.query(PriceObservation)
        .filter(*_filters(city, category))
        .order_by(PriceObservation.observed_at.desc())
        .limit(limit)
        .all()
    )


@router.get("/summary")
def price_summary(
    city: str = Query(min_length=1, max_length=100),
    category: str = Query(min_length=1, max_length=80),
    db: Session = Depends(get_db),
):
    avg, minimum, maximum, count = (
        db.query(
            func.avg(PriceObservation.price),
            func.min(PriceObservation.price),
            func.max(PriceObservation.price),
            func.count(PriceObservation.id),
        )
        .filter(*_filters(city, category))
        .one()
    )

    def num(v):
        return float(v) if v is not None else None

    return {
        "city": city,
        "category": category,
        "average": num(avg),
        "minimum": num(minimum),
        "maximum": num(maximum),
        "observations": count,
    }
