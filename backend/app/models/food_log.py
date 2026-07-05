"""Food log database model."""

from sqlalchemy import Column, Integer, String, Date, ForeignKey
from sqlalchemy.orm import relationship
from datetime import date as date_type

from app.database import Base


class FoodLog(Base):
    """Meal / food entry model."""

    __tablename__ = "food_logs"

    id = Column(Integer, primary_key=True, index=True, autoincrement=True)
    user_id = Column(Integer, ForeignKey("users.id"), nullable=False, index=True)
    date = Column(Date, default=date_type.today, nullable=False)
    meal_type = Column(String(50), nullable=False)  # Breakfast, Lunch, Dinner, Snack
    food_name = Column(String(200), nullable=False)
    calories = Column(Integer, nullable=True)
    protein = Column(Float, nullable=True)  # grams
    carbs = Column(Float, nullable=True)  # grams
    fat = Column(Float, nullable=True)  # grams
    notes = Column(String(500), nullable=True)

    # Relationships
    user = relationship("User", back_populates="food_logs")
