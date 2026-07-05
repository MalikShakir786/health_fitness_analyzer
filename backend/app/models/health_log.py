"""Health log database model."""

from sqlalchemy import Column, Integer, Float, String, Date, ForeignKey
from sqlalchemy.orm import relationship
from datetime import date as date_type

from app.database import Base


class HealthLog(Base):
    """Daily health entry model."""

    __tablename__ = "health_logs"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    date = Column(Date, default=date_type.today, nullable=False)
    weight = Column(Float, nullable=True)  # kg
    water = Column(Float, nullable=True)  # liters
    sleep = Column(Float, nullable=True)  # hours
    steps = Column(Integer, nullable=True)
    calories_consumed = Column(Integer, nullable=True)
    calories_burned = Column(Integer, nullable=True)
    heart_rate = Column(Integer, nullable=True)  # BPM
    blood_pressure_sys = Column(Integer, nullable=True)
    blood_pressure_dia = Column(Integer, nullable=True)
    exercise_minutes = Column(Integer, nullable=True)
    notes = Column(String(500), nullable=True)

    # Relationships
    user = relationship("User", back_populates="health_logs")
