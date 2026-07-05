"""AI assistant service with RAG for fitness-related Q&A."""

import json
from datetime import date, timedelta
from typing import Optional

from sqlalchemy.orm import Session

from app.models.health_log import HealthLog
from app.models.workout_log import WorkoutLog
from app.models.food_log import FoodLog
from app.models.user import User
from app.services.analytics import (
    calculate_bmi,
    get_bmi_category,
    get_weekly_averages,
    get_standard_deviations,
    get_correlations,
)
from app.config import settings

# Fitness knowledge base for RAG context
FITNESS_KNOWLEDGE = """
## Health & Fitness Knowledge Base

### BMI Categories
- Underweight: BMI < 18.5
- Normal: 18.5 ≤ BMI < 25
- Overweight: 25 ≤ BMI < 30
- Obese: BMI ≥ 30

### Daily Recommendations
- Water intake: 2.5–3.7 liters for men, 2.0–2.7 liters for women
- Sleep: 7–9 hours for adults
- Steps: 10,000 steps per day
- Exercise: At least 150 minutes of moderate activity per week
- Calorie deficit for weight loss: 500 kcal/day for ~0.5 kg/week loss

### Weight Management
- A calorie surplus of 500 kcal/day leads to ~0.5 kg weight gain per week
- Sleep deprivation increases cortisol, which promotes weight gain
- Consistent exercise improves metabolism and weight regulation
- Hydration supports metabolism and can aid weight management

### Exercise Benefits
- Running: 400-600 calories/hour
- Cycling: 300-500 calories/hour
- Swimming: 400-700 calories/hour
- Walking: 200-350 calories/hour
- Yoga: 150-300 calories/hour
- Gym/Weightlifting: 200-400 calories/hour

### Sleep & Recovery
- Poor sleep (<6 hours) affects hormone regulation (leptin, ghrelin)
- Sleep quality affects muscle recovery and immune function
- Consistent sleep schedule improves overall health markers
"""


def _get_user_context(db: Session, user: User, days: int = 30) -> str:
    """Build a context string from the user's recent data for RAG."""
    context_parts = []
    today = date.today()
    start_date = today - timedelta(days=days)

    # User profile
    context_parts.append(f"User Profile: Name={user.name}, Height={user.height}cm, Age={user.age}, Gender={user.gender}")

    # Recent health logs
    health_logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user.id, HealthLog.date >= start_date)
        .order_by(HealthLog.date.desc())
        .limit(30)
        .all()
    )

    if health_logs:
        context_parts.append("\n## Recent Health Data (last 30 days):")
        for log in health_logs[:10]:  # Last 10 entries
            parts = [f"Date: {log.date}"]
            if log.weight: parts.append(f"Weight: {log.weight}kg")
            if log.water: parts.append(f"Water: {log.water}L")
            if log.sleep: parts.append(f"Sleep: {log.sleep}h")
            if log.steps: parts.append(f"Steps: {log.steps}")
            if log.calories_consumed: parts.append(f"Calories In: {log.calories_consumed}")
            if log.calories_burned: parts.append(f"Calories Out: {log.calories_burned}")
            if log.heart_rate: parts.append(f"HR: {log.heart_rate}bpm")
            if log.exercise_minutes: parts.append(f"Exercise: {log.exercise_minutes}min")
            context_parts.append(" | ".join(parts))

    # Recent workout logs
    workout_logs = (
        db.query(WorkoutLog)
        .filter(WorkoutLog.user_id == user.id, WorkoutLog.date >= start_date)
        .order_by(WorkoutLog.date.desc())
        .limit(20)
        .all()
    )

    if workout_logs:
        context_parts.append("\n## Recent Workouts:")
        for log in workout_logs[:10]:
            parts = [f"Date: {log.date}", f"Exercise: {log.exercise}", f"Duration: {log.duration}min"]
            if log.calories_burned: parts.append(f"Calories: {log.calories_burned}")
            if log.distance: parts.append(f"Distance: {log.distance}km")
            context_parts.append(" | ".join(parts))

    # Recent food logs
    food_logs = (
        db.query(FoodLog)
        .filter(FoodLog.user_id == user.id, FoodLog.date >= start_date)
        .order_by(FoodLog.date.desc())
        .limit(30)
        .all()
    )

    if food_logs:
        context_parts.append("\n## Recent Meals:")
        for log in food_logs[:10]:
            parts = [f"Date: {log.date}", f"Meal: {log.meal_type}", f"Food: {log.food_name}"]
            if log.calories: parts.append(f"Calories: {log.calories}")
            context_parts.append(" | ".join(parts))

    # Analytics
    weekly = get_weekly_averages(db, user.id)
    context_parts.append(f"\n## Weekly Averages: {json.dumps(weekly)}")

    std_devs = get_standard_deviations(db, user.id)
    if std_devs:
        context_parts.append(f"## Variability: {json.dumps(std_devs)}")

    correlations = get_correlations(db, user.id)
    if correlations:
        context_parts.append(f"## Correlations: {json.dumps(correlations)}")

    # BMI
    if user.height and health_logs:
        latest_weight = next((l.weight for l in health_logs if l.weight), None)
        if latest_weight:
            bmi = calculate_bmi(latest_weight, user.height)
            category = get_bmi_category(bmi)
            context_parts.append(f"## Current BMI: {bmi} ({category})")

    return "\n".join(context_parts)


async def chat_with_ai(db: Session, user: User, question: str) -> str:
    """
    Process a user's fitness question using RAG.

    1. Retrieve relevant user data
    2. Combine with fitness knowledge base
    3. Send to LLM for grounded response
    """
    # Build context
    user_context = _get_user_context(db, user)

    # If OpenAI key is configured, use OpenAI
    if settings.OPENAI_API_KEY and settings.OPENAI_API_KEY != "your-openai-api-key-here":
        return await _ask_openai(question, user_context)

    # Fallback: generate a rule-based response
    return _generate_fallback_response(db, user, question)


async def _ask_openai(question: str, user_context: str) -> str:
    """Send question + context to OpenAI GPT for a grounded response."""
    try:
        from openai import AsyncOpenAI

        client = AsyncOpenAI(api_key=settings.OPENAI_API_KEY)

        system_prompt = f"""You are an AI Health & Fitness Assistant. You analyze the user's personal health data 
and provide personalized, actionable advice. Be encouraging but honest.

Always base your responses on the user's actual data provided below. If the data is insufficient 
to answer a question, say so and suggest what data the user should log.

{FITNESS_KNOWLEDGE}

{user_context}
"""
        response = await client.chat.completions.create(
            model="gpt-3.5-turbo",
            messages=[
                {"role": "system", "content": system_prompt},
                {"role": "user", "content": question},
            ],
            max_tokens=500,
            temperature=0.7,
        )

        return response.choices[0].message.content

    except Exception as e:
        return f"I'm having trouble connecting to the AI service. Please try again later. (Error: {str(e)})"


def _generate_fallback_response(db: Session, user: User, question: str) -> str:
    """Generate a rule-based response when OpenAI is not available."""
    question_lower = question.lower()
    today = date.today()
    month_ago = today - timedelta(days=30)

    # Get recent data
    health_logs = (
        db.query(HealthLog)
        .filter(HealthLog.user_id == user.id, HealthLog.date >= month_ago)
        .order_by(HealthLog.date.desc())
        .all()
    )

    workout_logs = (
        db.query(WorkoutLog)
        .filter(WorkoutLog.user_id == user.id, WorkoutLog.date >= month_ago)
        .order_by(WorkoutLog.date.desc())
        .all()
    )

    weekly = get_weekly_averages(db, user.id)

    # Weight-related questions
    if any(word in question_lower for word in ["weight", "gain", "lose", "bmi"]):
        if health_logs:
            weights = [l.weight for l in health_logs if l.weight]
            if len(weights) >= 2:
                change = round(weights[0] - weights[-1], 1)
                avg_cal = weekly.get("avg_calories", 0)
                avg_sleep = weekly.get("avg_sleep", 0)

                response = f"Over the last month, your weight changed by {'+' if change > 0 else ''}{change} kg. "
                if change > 0:
                    response += f"Your average calorie intake is {avg_cal:.0f} kcal/day. "
                    if avg_sleep < 7:
                        response += f"Your average sleep is only {avg_sleep:.1f} hours, which can affect weight regulation. "
                    response += "Consider reviewing your meal portions and maintaining a consistent exercise routine."
                else:
                    response += "Great progress! Keep up your current routine."
                return response

    # Sleep-related questions
    if "sleep" in question_lower:
        avg_sleep = weekly.get("avg_sleep", 0)
        if avg_sleep > 0:
            response = f"Your average sleep this week is {avg_sleep:.1f} hours. "
            if avg_sleep < 7:
                response += "This is below the recommended 7-9 hours. Try maintaining a consistent sleep schedule."
            elif avg_sleep > 9:
                response += "This is above the recommended range. Oversleeping can sometimes indicate other issues."
            else:
                response += "This is within the healthy recommended range of 7-9 hours!"
            return response

    # Exercise-related questions
    if any(word in question_lower for word in ["exercise", "workout", "burn", "calories burned"]):
        if workout_logs:
            total_workouts = len(workout_logs)
            total_cal = sum(w.calories_burned or 0 for w in workout_logs)
            exercises = {}
            for w in workout_logs:
                exercises[w.exercise] = exercises.get(w.exercise, 0) + 1

            top_exercise = max(exercises, key=exercises.get) if exercises else "None"
            response = f"In the last month, you completed {total_workouts} workouts, burning approximately {total_cal} calories. "
            response += f"Your most frequent activity is {top_exercise}. "
            if total_workouts < 12:
                response += "Try to aim for at least 3-4 workouts per week."
            else:
                response += "Great consistency with your workouts!"
            return response

    # Water-related questions
    if "water" in question_lower or "hydrat" in question_lower:
        avg_water = weekly.get("avg_water", 0)
        if avg_water > 0:
            response = f"Your average water intake this week is {avg_water:.1f} liters. "
            if avg_water < 2.0:
                response += "This is below the recommended 2.5-3.7 liters per day. Try keeping a water bottle nearby!"
            elif avg_water >= 2.5:
                response += "Great job staying hydrated!"
            else:
                response += "You're close to the recommended amount. Try to increase slightly."
            return response

    # Calorie-related questions
    if "calorie" in question_lower:
        avg_cal = weekly.get("avg_calories", 0)
        if avg_cal > 0:
            return f"Your average daily calorie intake this week is {avg_cal:.0f} kcal. A typical adult needs 1,800-2,500 kcal depending on activity level."

    # Default response
    return (
        "Based on your current data, I'd recommend focusing on consistent daily logging to get more accurate insights. "
        "Try asking about specific metrics like weight trends, sleep patterns, exercise frequency, or water intake!"
    )
