"""Food log Pydantic schemas."""

from pydantic import BaseModel
from typing import Optional
from datetime import date


class FoodLogCreate(BaseModel):
    """Schema for creating a food log entry."""
    date: Optional[date] = None
    meal_type: str  # Breakfast, Lunch, Dinner, Snack
    food_name: str
    calories: Optional[int] = None
    protein: Optional[float] = None
    carbs: Optional[float] = None
    fat: Optional[float] = None
    notes: Optional[str] = None


class FoodLogResponse(BaseModel):
    """Schema for food log response."""
    id: int
    user_id: int
    date: date
    meal_type: str
    food_name: str
    calories: Optional[int] = None
    protein: Optional[float] = None
    carbs: Optional[float] = None
    fat: Optional[float] = None
    notes: Optional[str] = None

    model_config = {"from_attributes": True}
