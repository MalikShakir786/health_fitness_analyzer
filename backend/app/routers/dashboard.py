"""Dashboard API router."""

from fastapi import APIRouter, Depends
from sqlalchemy.orm import Session
from datetime import date

from app.database import get_db
from app.models.user import User
from app.models.health_log import HealthLog
from app.schemas.dashboard import DashboardResponse, TodaySummary, WeeklyAverages
from app.utils.auth import get_current_user
from app.services.analytics import (
    calculate_bmi,
    get_bmi_category,
    get_weekly_averages,
    generate_insights,
    get_weight_trend,
    get_calories_trend,
)
from app.services.charts import generate_all_charts

router = APIRouter(prefix="/dashboard", tags=["Dashboard"])


@router.get("/", response_model=DashboardResponse)
def get_dashboard(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get the full dashboard summary for the current user."""
    today = date.today()

    # Today's health entry
    today_log = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == current_user.id, HealthLog.date == today)
        .first()
    )

    today_summary = TodaySummary(
        calories_consumed=today_log.calories_consumed or 0 if today_log else 0,
        calories_burned=today_log.calories_burned or 0 if today_log else 0,
        water_intake=today_log.water or 0.0 if today_log else 0.0,
        weight=today_log.weight if today_log else None,
        sleep_hours=today_log.sleep if today_log else None,
        steps=today_log.steps or 0 if today_log else 0,
        exercise_minutes=today_log.exercise_minutes or 0 if today_log else 0,
        heart_rate=today_log.heart_rate if today_log else None,
    )

    # Weekly averages
    weekly = get_weekly_averages(db, current_user.id)
    weekly_averages = WeeklyAverages(**weekly)

    # BMI
    bmi = None
    bmi_category = None
    if current_user.height:
        weight = today_summary.weight
        if not weight:
            # Use latest weight
            latest = (
                db.query(HealthLog)
                .filter(HealthLog.user_id == current_user.id, HealthLog.weight.isnot(None))
                .order_by(HealthLog.date.desc())
                .first()
            )
            if latest:
                weight = latest.weight

        if weight:
            bmi = calculate_bmi(weight, current_user.height)
            bmi_category = get_bmi_category(bmi)

    # Insights
    insights = generate_insights(db, current_user.id, current_user)

    # Trends
    weight_trend = get_weight_trend(db, current_user.id)
    calories_trend = get_calories_trend(db, current_user.id)

    return DashboardResponse(
        today=today_summary,
        weekly_averages=weekly_averages,
        bmi=bmi,
        bmi_category=bmi_category,
        insights=insights,
        weight_trend=weight_trend,
        calories_trend=calories_trend,
    )


@router.get("/charts")
def get_charts(
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get all Matplotlib-generated charts as base64 images."""
    charts = generate_all_charts(db, current_user.id)
    return charts
