"""Health log Pydantic schemas."""

from pydantic import BaseModel
from typing import Optional
from datetime import date


class HealthLogCreate(BaseModel):
    """Schema for creating a health log entry."""
    date: Optional[date] = None
    weight: Optional[float] = None
    water: Optional[float] = None
    sleep: Optional[float] = None
    steps: Optional[int] = None
    calories_consumed: Optional[int] = None
    calories_burned: Optional[int] = None
    heart_rate: Optional[int] = None
    blood_pressure_sys: Optional[int] = None
    blood_pressure_dia: Optional[int] = None
    exercise_minutes: Optional[int] = None
    notes: Optional[str] = None


class HealthLogUpdate(BaseModel):
    """Schema for updating a health log entry."""
    weight: Optional[float] = None
    water: Optional[float] = None
    sleep: Optional[float] = None
    steps: Optional[int] = None
    calories_consumed: Optional[int] = None
    calories_burned: Optional[int] = None
    heart_rate: Optional[int] = None
    blood_pressure_sys: Optional[int] = None
    blood_pressure_dia: Optional[int] = None
    exercise_minutes: Optional[int] = None
    notes: Optional[str] = None


class HealthLogResponse(BaseModel):
    """Schema for health log response."""
    id: int
    user_id: int
    date: date
    weight: Optional[float] = None
    water: Optional[float] = None
    sleep: Optional[float] = None
    steps: Optional[int] = None
    calories_consumed: Optional[int] = None
    calories_burned: Optional[int] = None
    heart_rate: Optional[int] = None
    blood_pressure_sys: Optional[int] = None
    blood_pressure_dia: Optional[int] = None
    exercise_minutes: Optional[int] = None
    notes: Optional[str] = None

    model_config = {"from_attributes": True}
