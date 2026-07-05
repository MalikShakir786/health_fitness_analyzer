"""Dashboard Pydantic schemas."""

from pydantic import BaseModel
from typing import Optional


class TodaySummary(BaseModel):
    """Today's health summary."""
    calories_consumed: int = 0
    calories_burned: int = 0
    water_intake: float = 0.0
    weight: Optional[float] = None
    sleep_hours: Optional[float] = None
    steps: int = 0
    exercise_minutes: int = 0
    heart_rate: Optional[int] = None


class WeeklyAverages(BaseModel):
    """Weekly averages for key metrics."""
    avg_sleep: float = 0.0
    avg_calories: float = 0.0
    avg_water: float = 0.0
    avg_exercise: float = 0.0
    avg_steps: float = 0.0
    avg_heart_rate: float = 0.0


class DashboardResponse(BaseModel):
    """Full dashboard response."""
    today: TodaySummary
    weekly_averages: WeeklyAverages
    bmi: Optional[float] = None
    bmi_category: Optional[str] = None
    insights: list[str] = []
    weight_trend: list[dict] = []
    calories_trend: list[dict] = []
