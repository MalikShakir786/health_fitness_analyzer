"""Analytics service using Pandas and NumPy for health data analysis."""

import pandas as pd
import numpy as np
from sqlalchemy.orm import Session
from datetime import date, timedelta
from typing import Optional

from app.models.health_log import HealthLog
from app.models.workout_log import WorkoutLog
from app.models.food_log import FoodLog
from app.models.user import User


def _health_logs_to_df(logs: list[HealthLog]) -> pd.DataFrame:
    """Convert health logs to a Pandas DataFrame."""
    if not logs:
        return pd.DataFrame()

    data = []
    for log in logs:
        data.append({
            "date": log.date,
            "weight": log.weight,
            "water": log.water,
            "sleep": log.sleep,
            "steps": log.steps,
            "calories_consumed": log.calories_consumed,
            "calories_burned": log.calories_burned,
            "heart_rate": log.heart_rate,
            "exercise_minutes": log.exercise_minutes,
        })
    df = pd.DataFrame(data)
    df["date"] = pd.to_datetime(df["date"])
    return df.sort_values("date")


def _workout_logs_to_df(logs: list[WorkoutLog]) -> pd.DataFrame:
    """Convert workout logs to a Pandas DataFrame."""
    if not logs:
        return pd.DataFrame()

    data = []
    for log in logs:
        data.append({
            "date": log.date,
            "exercise": log.exercise,
            "duration": log.duration,
            "calories_burned": log.calories_burned,
            "distance": log.distance,
        })
    df = pd.DataFrame(data)
    df["date"] = pd.to_datetime(df["date"])
    return df.sort_values("date")


def calculate_bmi(weight_kg: Optional[float], height_cm: Optional[float]) -> Optional[float]:
    """Calculate BMI = weight(kg) / height(m)²."""
    if weight_kg and height_cm and height_cm > 0:
        height_m = height_cm / 100.0
        return round(weight_kg / (height_m ** 2), 1)
    return None


def get_bmi_category(bmi: Optional[float]) -> Optional[str]:
    """Get BMI category label."""
    if bmi is None:
        return None
    if bmi < 18.5:
        return "Underweight"
    elif bmi < 25:
        return "Normal"
    elif bmi < 30:
        return "Overweight"
    else:
        return "Obese"


def get_weekly_averages(db: Session, user_id: int) -> dict:
    """Calculate weekly averages for health metrics."""
    week_ago = date.today() - timedelta(days=7)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= week_ago)
        .all()
    )
    df = _health_logs_to_df(logs)

    if df.empty:
        return {
            "avg_sleep": 0.0,
            "avg_calories": 0.0,
            "avg_water": 0.0,
            "avg_exercise": 0.0,
            "avg_steps": 0.0,
            "avg_heart_rate": 0.0,
        }

    return {
        "avg_sleep": round(df["sleep"].mean(), 1) if df["sleep"].notna().any() else 0.0,
        "avg_calories": round(df["calories_consumed"].mean(), 0) if df["calories_consumed"].notna().any() else 0.0,
        "avg_water": round(df["water"].mean(), 2) if df["water"].notna().any() else 0.0,
        "avg_exercise": round(df["exercise_minutes"].mean(), 0) if df["exercise_minutes"].notna().any() else 0.0,
        "avg_steps": round(df["steps"].mean(), 0) if df["steps"].notna().any() else 0.0,
        "avg_heart_rate": round(df["heart_rate"].mean(), 0) if df["heart_rate"].notna().any() else 0.0,
    }


def get_standard_deviations(db: Session, user_id: int, days: int = 30) -> dict:
    """Calculate standard deviations to find consistency."""
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date)
        .all()
    )
    df = _health_logs_to_df(logs)

    if df.empty:
        return {}

    result = {}
    for col in ["weight", "sleep", "calories_consumed", "water"]:
        if col in df.columns and df[col].notna().any():
            result[f"{col}_std"] = round(float(np.std(df[col].dropna())), 2)

    return result


def get_correlations(db: Session, user_id: int, days: int = 90) -> dict:
    """Calculate correlations between health metrics."""
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date)
        .all()
    )
    df = _health_logs_to_df(logs)

    if df.empty or len(df) < 3:
        return {}

    correlations = {}
    pairs = [
        ("sleep", "weight"),
        ("exercise_minutes", "calories_burned"),
        ("water", "weight"),
    ]

    for col1, col2 in pairs:
        if col1 in df.columns and col2 in df.columns:
            valid = df[[col1, col2]].dropna()
            if len(valid) >= 3:
                corr = float(np.corrcoef(valid[col1], valid[col2])[0, 1])
                if not np.isnan(corr):
                    correlations[f"{col1}_vs_{col2}"] = round(corr, 3)

    return correlations


def get_weight_trend(db: Session, user_id: int, days: int = 30) -> list[dict]:
    """Get weight trend data for charting."""
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(
            HealthLog.user_id == user_id,
            HealthLog.date >= start_date,
            HealthLog.weight.isnot(None),
        )
        .order_by(HealthLog.date)
        .all()
    )
    return [{"date": str(log.date), "weight": log.weight} for log in logs]


def get_calories_trend(db: Session, user_id: int, days: int = 7) -> list[dict]:
    """Get calories consumed vs burned for charting."""
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date)
        .order_by(HealthLog.date)
        .all()
    )
    return [
        {
            "date": str(log.date),
            "consumed": log.calories_consumed or 0,
            "burned": log.calories_burned or 0,
        }
        for log in logs
    ]


def generate_insights(db: Session, user_id: int, user: User) -> list[str]:
    """Generate AI-style text insights from user data."""
    insights = []
    today = date.today()

    # Get last 30 days of health data
    month_ago = today - timedelta(days=30)
    two_months_ago = today - timedelta(days=60)

    recent_logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= month_ago)
        .all()
    )
    older_logs = (
        db.query(HealthLog)
        .filter(
            HealthLog.user_id == user_id,
            HealthLog.date >= two_months_ago,
            HealthLog.date < month_ago,
        )
        .all()
    )

    recent_df = _health_logs_to_df(recent_logs)
    older_df = _health_logs_to_df(older_logs)

    if recent_df.empty:
        insights.append("Start logging your daily health data to get personalized insights!")
        return insights

    # Weight trend insight
    if recent_df["weight"].notna().any():
        weights = recent_df["weight"].dropna()
        if len(weights) >= 2:
            weight_change = round(weights.iloc[-1] - weights.iloc[0], 1)
            if weight_change < 0:
                insights.append(f"✓ Weight decreased by {abs(weight_change)} kg in the last month.")
            elif weight_change > 0:
                insights.append(f"↑ Weight increased by {weight_change} kg in the last month.")
            else:
                insights.append("✓ Weight has been stable this month.")

    # Water intake improvement
    if not older_df.empty and recent_df["water"].notna().any() and older_df["water"].notna().any():
        recent_water = recent_df["water"].mean()
        older_water = older_df["water"].mean()
        if older_water > 0:
            change_pct = round(((recent_water - older_water) / older_water) * 100, 0)
            if change_pct > 0:
                insights.append(f"✓ Water intake improved by {int(change_pct)}%.")
            elif change_pct < -10:
                insights.append(f"⚠ Water intake decreased by {int(abs(change_pct))}%. Stay hydrated!")

    # Sleep insight
    if not older_df.empty and recent_df["sleep"].notna().any() and older_df["sleep"].notna().any():
        recent_sleep = round(recent_df["sleep"].mean(), 1)
        older_sleep = round(older_df["sleep"].mean(), 1)
        if recent_sleep > older_sleep:
            insights.append(f"✓ Average sleep increased from {older_sleep} to {recent_sleep} hours.")
        elif recent_sleep < older_sleep - 0.5:
            insights.append(f"⚠ Average sleep decreased from {older_sleep} to {recent_sleep} hours.")

    # Exercise consistency
    if recent_df["exercise_minutes"].notna().any():
        exercise_days = recent_df[recent_df["exercise_minutes"] > 0].shape[0]
        total_days = len(recent_df)
        if total_days > 0:
            consistency = round((exercise_days / total_days) * 100, 0)
            insights.append(f"✓ Exercise consistency: {int(consistency)}% of logged days.")

    # Workout analysis
    recent_workouts = (
        db.query(WorkoutLog)
        .filter(WorkoutLog.user_id == user_id, WorkoutLog.date >= month_ago)
        .all()
    )
    if recent_workouts:
        workout_df = _workout_logs_to_df(recent_workouts)
        if not workout_df.empty:
            # Most frequent exercise
            if "exercise" in workout_df.columns:
                top_exercise = workout_df["exercise"].mode()
                if len(top_exercise) > 0:
                    insights.append(f"✓ {top_exercise.iloc[0]} is your most frequent activity.")

            # Average calories per workout
            if workout_df["calories_burned"].notna().any():
                avg_cal = round(workout_df["calories_burned"].mean(), 0)
                insights.append(f"✓ You burn an average of {int(avg_cal)} calories per workout.")

    # Weekend vs weekday calories
    if recent_df["calories_consumed"].notna().any() and "date" in recent_df.columns:
        recent_df["day_of_week"] = recent_df["date"].dt.dayofweek
        weekday_cal = recent_df[recent_df["day_of_week"] < 5]["calories_consumed"].mean()
        weekend_cal = recent_df[recent_df["day_of_week"] >= 5]["calories_consumed"].mean()
        if weekday_cal > 0 and weekend_cal > 0 and not np.isnan(weekday_cal) and not np.isnan(weekend_cal):
            if weekend_cal > weekday_cal * 1.1:
                pct = round(((weekend_cal - weekday_cal) / weekday_cal) * 100, 0)
                insights.append(f"✓ Weekend calorie intake is {int(pct)}% higher than weekdays.")

    # BMI insight
    if user.height and recent_df["weight"].notna().any():
        latest_weight = recent_df["weight"].dropna().iloc[-1]
        bmi = calculate_bmi(latest_weight, user.height)
        category = get_bmi_category(bmi)
        if bmi and category:
            insights.append(f"✓ Your current BMI is {bmi} ({category}).")

    if not insights:
        insights.append("Keep logging your data to unlock personalized insights!")

    return insights
