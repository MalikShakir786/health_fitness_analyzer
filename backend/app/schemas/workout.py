"""Workout log Pydantic schemas."""

from pydantic import BaseModel
from typing import Optional
from datetime import date


class WorkoutLogCreate(BaseModel):
    """Schema for creating a workout log entry."""
    date: Optional[date] = None
    exercise: str
    duration: int  # minutes
    calories_burned: Optional[int] = None
    distance: Optional[float] = None
    notes: Optional[str] = None


class WorkoutLogResponse(BaseModel):
    """Schema for workout log response."""
    id: int
    user_id: int
    date: date
    exercise: str
    duration: int
    calories_burned: Optional[int] = None
    distance: Optional[float] = None
    notes: Optional[str] = None

    model_config = {"from_attributes": True}
