"""Workout log API router."""

from fastapi import APIRouter, Depends, Query, status
from sqlalchemy.orm import Session
from datetime import date
from typing import Optional

from app.database import get_db
from app.models.user import User
from app.models.workout_log import WorkoutLog
from app.schemas.workout import WorkoutLogCreate, WorkoutLogResponse
from app.utils.auth import get_current_user

router = APIRouter(prefix="/workout", tags=["Workout"])


@router.post("/add", response_model=WorkoutLogResponse, status_code=status.HTTP_201_CREATED)
def add_workout(
    data: WorkoutLogCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Log a workout session."""
    workout = WorkoutLog(
        user_id=current_user.id,
        date=data.date or date.today(),
        exercise=data.exercise,
        duration=data.duration,
        calories_burned=data.calories_burned,
        distance=data.distance,
        notes=data.notes,
    )
    db.add(workout)
    db.commit()
    db.refresh(workout)
    return WorkoutLogResponse.model_validate(workout)


@router.get("/history", response_model=list[WorkoutLogResponse])
def get_workout_history(
    start_date: Optional[date] = Query(None),
    end_date: Optional[date] = Query(None),
    exercise: Optional[str] = Query(None, description="Filter by exercise type"),
    limit: int = Query(100, ge=1, le=500),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get workout history with optional filters."""
    query = db.query(WorkoutLog).filter(WorkoutLog.user_id == current_user.id)

    if start_date:
        query = query.filter(WorkoutLog.date >= start_date)
    if end_date:
        query = query.filter(WorkoutLog.date <= end_date)
    if exercise:
        query = query.filter(WorkoutLog.exercise.ilike(f"%{exercise}%"))

    workouts = query.order_by(WorkoutLog.date.desc()).limit(limit).all()
    return [WorkoutLogResponse.model_validate(w) for w in workouts]
