"""Chart generation service using Matplotlib."""

import matplotlib
matplotlib.use("Agg")  # Non-interactive backend

import matplotlib.pyplot as plt
import matplotlib.dates as mdates
import numpy as np
import pandas as pd
import io
import base64
from datetime import date, timedelta
from sqlalchemy.orm import Session

from app.models.health_log import HealthLog
from app.models.workout_log import WorkoutLog


# Chart styling constants
COLORS = {
    "primary": "#6C63FF",
    "secondary": "#FF6584",
    "accent": "#00D9A6",
    "warning": "#FFB347",
    "bg": "#1A1A2E",
    "surface": "#16213E",
    "text": "#E0E0E0",
    "grid": "#2A2A4A",
}

PIE_COLORS = ["#6C63FF", "#FF6584", "#00D9A6", "#FFB347", "#4ECDC4", "#FF6B6B", "#C44DFF", "#FFD93D"]


def _setup_dark_style():
    """Apply dark theme styling to matplotlib."""
    plt.rcParams.update({
        "figure.facecolor": COLORS["bg"],
        "axes.facecolor": COLORS["surface"],
        "axes.edgecolor": COLORS["grid"],
        "axes.labelcolor": COLORS["text"],
        "text.color": COLORS["text"],
        "xtick.color": COLORS["text"],
        "ytick.color": COLORS["text"],
        "grid.color": COLORS["grid"],
        "grid.alpha": 0.3,
        "font.size": 12,
        "font.family": "sans-serif",
    })


def _fig_to_base64(fig: plt.Figure) -> str:
    """Convert a matplotlib figure to a base64 PNG string."""
    buf = io.BytesIO()
    fig.savefig(buf, format="png", dpi=150, bbox_inches="tight", facecolor=fig.get_facecolor())
    plt.close(fig)
    buf.seek(0)
    return base64.b64encode(buf.read()).decode("utf-8")


def generate_weight_trend(db: Session, user_id: int, days: int = 30) -> str:
    """Generate a weight trend line chart."""
    _setup_dark_style()
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date, HealthLog.weight.isnot(None))
        .order_by(HealthLog.date)
        .all()
    )

    fig, ax = plt.subplots(figsize=(10, 5))

    if logs:
        dates = [log.date for log in logs]
        weights = [log.weight for log in logs]

        ax.plot(dates, weights, color=COLORS["primary"], linewidth=2.5, marker="o",
                markersize=6, markerfacecolor=COLORS["accent"], markeredgecolor=COLORS["primary"])
        ax.fill_between(dates, weights, alpha=0.15, color=COLORS["primary"])
        ax.xaxis.set_major_formatter(mdates.DateFormatter("%b %d"))
        ax.xaxis.set_major_locator(mdates.AutoDateLocator())
        fig.autofmt_xdate()

    ax.set_title("Weight Trend", fontsize=16, fontweight="bold", pad=15)
    ax.set_ylabel("Weight (kg)")
    ax.grid(True, alpha=0.3)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    return _fig_to_base64(fig)


def generate_calories_chart(db: Session, user_id: int, days: int = 7) -> str:
    """Generate a calories consumed vs burned bar chart."""
    _setup_dark_style()
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date)
        .order_by(HealthLog.date)
        .all()
    )

    fig, ax = plt.subplots(figsize=(10, 5))

    if logs:
        dates = [log.date.strftime("%a") for log in logs]
        consumed = [log.calories_consumed or 0 for log in logs]
        burned = [log.calories_burned or 0 for log in logs]

        x = np.arange(len(dates))
        width = 0.35
        ax.bar(x - width / 2, consumed, width, label="Consumed", color=COLORS["secondary"], alpha=0.85, borderRadius=5)
        ax.bar(x + width / 2, burned, width, label="Burned", color=COLORS["accent"], alpha=0.85)
        ax.set_xticks(x)
        ax.set_xticklabels(dates)
        ax.legend(loc="upper right", framealpha=0.8)

    ax.set_title("Calories: Consumed vs Burned", fontsize=16, fontweight="bold", pad=15)
    ax.set_ylabel("Calories (kcal)")
    ax.grid(True, axis="y", alpha=0.3)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    return _fig_to_base64(fig)


def generate_sleep_chart(db: Session, user_id: int, days: int = 14) -> str:
    """Generate a sleep hours line chart."""
    _setup_dark_style()
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date, HealthLog.sleep.isnot(None))
        .order_by(HealthLog.date)
        .all()
    )

    fig, ax = plt.subplots(figsize=(10, 5))

    if logs:
        dates = [log.date for log in logs]
        sleep_hours = [log.sleep for log in logs]

        ax.plot(dates, sleep_hours, color=COLORS["accent"], linewidth=2.5, marker="s",
                markersize=6, markerfacecolor=COLORS["warning"])
        ax.axhline(y=7, color=COLORS["secondary"], linestyle="--", alpha=0.5, label="Recommended (7h)")
        ax.axhline(y=9, color=COLORS["secondary"], linestyle="--", alpha=0.5, label="Max recommended (9h)")
        ax.fill_between(dates, 7, 9, alpha=0.08, color=COLORS["accent"])
        ax.xaxis.set_major_formatter(mdates.DateFormatter("%b %d"))
        fig.autofmt_xdate()
        ax.legend(loc="upper right", framealpha=0.8)

    ax.set_title("Sleep Pattern", fontsize=16, fontweight="bold", pad=15)
    ax.set_ylabel("Hours")
    ax.grid(True, alpha=0.3)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    return _fig_to_base64(fig)


def generate_water_chart(db: Session, user_id: int, days: int = 7) -> str:
    """Generate a water intake bar chart."""
    _setup_dark_style()
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date)
        .order_by(HealthLog.date)
        .all()
    )

    fig, ax = plt.subplots(figsize=(10, 5))

    if logs:
        dates = [log.date.strftime("%a") for log in logs]
        water = [log.water or 0 for log in logs]

        bars = ax.bar(dates, water, color=COLORS["primary"], alpha=0.85, width=0.6)
        ax.axhline(y=2.5, color=COLORS["accent"], linestyle="--", alpha=0.7, label="Daily goal (2.5L)")

        # Color bars above goal differently
        for bar, w in zip(bars, water):
            if w >= 2.5:
                bar.set_color(COLORS["accent"])
                bar.set_alpha(0.85)

        ax.legend(loc="upper right", framealpha=0.8)

    ax.set_title("Water Intake", fontsize=16, fontweight="bold", pad=15)
    ax.set_ylabel("Liters")
    ax.grid(True, axis="y", alpha=0.3)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    return _fig_to_base64(fig)


def generate_exercise_pie(db: Session, user_id: int, days: int = 30) -> str:
    """Generate an exercise type distribution pie chart."""
    _setup_dark_style()
    start_date = date.today() - timedelta(days=days)
    workouts = (
        db.query(WorkoutLog)
        .filter(WorkoutLog.user_id == user_id, WorkoutLog.date >= start_date)
        .all()
    )

    fig, ax = plt.subplots(figsize=(8, 8))

    if workouts:
        exercises = {}
        for w in workouts:
            exercises[w.exercise] = exercises.get(w.exercise, 0) + w.duration

        labels = list(exercises.keys())
        sizes = list(exercises.values())

        wedges, texts, autotexts = ax.pie(
            sizes, labels=labels, colors=PIE_COLORS[:len(labels)],
            autopct="%1.1f%%", startangle=90, pctdistance=0.75,
            textprops={"fontsize": 11, "color": COLORS["text"]},
        )
        for autotext in autotexts:
            autotext.set_fontweight("bold")

        # Add a circle at the center for a donut chart
        centre_circle = plt.Circle((0, 0), 0.50, fc=COLORS["bg"])
        ax.add_artist(centre_circle)
    else:
        ax.text(0.5, 0.5, "No workout data", ha="center", va="center",
                fontsize=14, color=COLORS["text"], transform=ax.transAxes)

    ax.set_title("Exercise Distribution", fontsize=16, fontweight="bold", pad=15)

    return _fig_to_base64(fig)


def generate_weight_histogram(db: Session, user_id: int, days: int = 90) -> str:
    """Generate a weight distribution histogram."""
    _setup_dark_style()
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user_id, HealthLog.date >= start_date, HealthLog.weight.isnot(None))
        .all()
    )

    fig, ax = plt.subplots(figsize=(10, 5))

    if logs:
        weights = [log.weight for log in logs]
        ax.hist(weights, bins=15, color=COLORS["primary"], alpha=0.8, edgecolor=COLORS["surface"])
        ax.axvline(x=np.mean(weights), color=COLORS["secondary"], linestyle="--",
                   linewidth=2, label=f"Mean: {np.mean(weights):.1f} kg")
        ax.legend(loc="upper right", framealpha=0.8)

    ax.set_title("Weight Distribution", fontsize=16, fontweight="bold", pad=15)
    ax.set_xlabel("Weight (kg)")
    ax.set_ylabel("Frequency")
    ax.grid(True, axis="y", alpha=0.3)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    return _fig_to_base64(fig)


def generate_sleep_vs_weight_scatter(db: Session, user_id: int, days: int = 90) -> str:
    """Generate a sleep vs weight scatter plot."""
    _setup_dark_style()
    start_date = date.today() - timedelta(days=days)
    logs = (
        db.query(HealthLog)
        .filter(
            HealthLog.user_id == user_id,
            HealthLog.date >= start_date,
            HealthLog.sleep.isnot(None),
            HealthLog.weight.isnot(None),
        )
        .all()
    )

    fig, ax = plt.subplots(figsize=(10, 5))

    if logs:
        sleep_hours = [log.sleep for log in logs]
        weights = [log.weight for log in logs]

        ax.scatter(sleep_hours, weights, c=COLORS["primary"], s=80, alpha=0.7,
                   edgecolors=COLORS["accent"], linewidths=1)

        # Add trend line
        if len(sleep_hours) >= 2:
            z = np.polyfit(sleep_hours, weights, 1)
            p = np.poly1d(z)
            x_line = np.linspace(min(sleep_hours), max(sleep_hours), 100)
            ax.plot(x_line, p(x_line), color=COLORS["secondary"], linestyle="--",
                    linewidth=2, alpha=0.7, label="Trend")
            ax.legend(loc="upper right", framealpha=0.8)

    ax.set_title("Sleep vs Weight", fontsize=16, fontweight="bold", pad=15)
    ax.set_xlabel("Sleep (hours)")
    ax.set_ylabel("Weight (kg)")
    ax.grid(True, alpha=0.3)
    ax.spines["top"].set_visible(False)
    ax.spines["right"].set_visible(False)

    return _fig_to_base64(fig)


def generate_all_charts(db: Session, user_id: int) -> dict:
    """Generate all available charts and return as base64 strings."""
    return {
        "weight_trend": generate_weight_trend(db, user_id),
        "calories": generate_calories_chart(db, user_id),
        "sleep": generate_sleep_chart(db, user_id),
        "water": generate_water_chart(db, user_id),
        "exercise_pie": generate_exercise_pie(db, user_id),
        "weight_histogram": generate_weight_histogram(db, user_id),
        "sleep_vs_weight": generate_sleep_vs_weight_scatter(db, user_id),
    }
