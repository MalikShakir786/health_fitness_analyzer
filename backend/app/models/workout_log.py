"""Workout log database model."""

from sqlalchemy import Column, Integer, Float, String, Date, ForeignKey
from sqlalchemy.orm import relationship
from datetime import date as date_type

from app.database import Base


class WorkoutLog(Base):
    """Workout session model."""

    __tablename__ = "workout_logs"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    date = Column(Date, default=date_type.today, nullable=False)
    exercise = Column(String(100), nullable=False)  # Running, Cycling, etc.
    duration = Column(Integer, nullable=False)  # minutes
    calories_burned = Column(Integer, nullable=True)
    distance = Column(Float, nullable=True)  # km
    notes = Column(String(500), nullable=True)

    # Relationships
    user = relationship("User", back_populates="workout_logs")
