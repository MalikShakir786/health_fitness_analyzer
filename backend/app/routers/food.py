"""Food log API router."""

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session
from datetime import date
from typing import Optional

from app.database import get_db
from app.models.user import User
from app.models.food_log import FoodLog
from app.schemas.food import FoodLogCreate, FoodLogResponse
from app.utils.auth import get_current_user

router = APIRouter(prefix="/food", tags=["Food"])


@router.post("/add", response_model=FoodLogResponse, status_code=status.HTTP_201_CREATED)
def add_food_entry(
    data: FoodLogCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Add a food / meal entry."""
    food = FoodLog(
        user_id=current_user.id,
        date=data.date or date.today(),
        meal_type=data.meal_type,
        food_name=data.food_name,
        calories=data.calories,
        protein=data.protein,
        carbs=data.carbs,
        fat=data.fat,
        notes=data.notes,
    )
    db.add(food)
    db.commit()
    db.refresh(food)
    return FoodLogResponse.model_validate(food)


@router.get("/history", response_model=list[FoodLogResponse])
def get_food_history(
    start_date: Optional[date] = Query(None),
    end_date: Optional[date] = Query(None),
    meal_type: Optional[str] = Query(None, description="Filter by meal type"),
    limit: int = Query(100, ge=1, le=500),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get food log history with optional filters."""
    query = db.query(FoodLog).filter(FoodLog.user_id == current_user.id)

    if start_date:
        query = query.filter(FoodLog.date >= start_date)
    if end_date:
        query = query.filter(FoodLog.date <= end_date)
    if meal_type:
        query = query.filter(FoodLog.meal_type.ilike(f"%{meal_type}%"))

    foods = query.order_by(FoodLog.date.desc()).limit(limit).all()
    return [FoodLogResponse.model_validate(f) for f in foods]
