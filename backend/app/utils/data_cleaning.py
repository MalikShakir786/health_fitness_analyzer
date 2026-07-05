"""Data cleaning utilities using Pandas."""

import pandas as pd
import numpy as np
from io import StringIO


def clean_health_csv(csv_content: str) -> pd.DataFrame:
    """
    Clean uploaded health CSV data.

    Steps:
    1. Remove duplicates
    2. Fill missing values with column means
    3. Convert dates to datetime
    4. Remove impossible values (negative weight, etc.)
    5. Standardize column names
    """
    df = pd.read_csv(StringIO(csv_content))

    # Standardize column names to lowercase with underscores
    df.columns = df.columns.str.strip().str.lower().str.replace(" ", "_")

    # Remove exact duplicates
    df.drop_duplicates(inplace=True)

    # Parse date column
    date_cols = [c for c in df.columns if "date" in c.lower()]
    for col in date_cols:
        df[col] = pd.to_datetime(df[col], errors="coerce")

    # Remove rows with invalid dates
    for col in date_cols:
        df = df.dropna(subset=[col])

    # Numeric columns to clean
    numeric_cols = df.select_dtypes(include=[np.number]).columns

    # Fill missing numeric values with column mean
    for col in numeric_cols:
        if df[col].notna().any():
            df[col] = df[col].fillna(df[col].mean())

    # Remove impossible values
    if "weight" in df.columns:
        df = df[df["weight"] > 0]
        df = df[df["weight"] < 500]  # No weight above 500 kg

    if "sleep" in df.columns:
        df = df[df["sleep"] >= 0]
        df = df[df["sleep"] <= 24]

    if "water" in df.columns:
        df = df[df["water"] >= 0]
        df = df[df["water"] <= 20]  # Max 20 liters

    if "steps" in df.columns:
        df = df[df["steps"] >= 0]

    if "heart_rate" in df.columns:
        df = df[df["heart_rate"] > 20]
        df = df[df["heart_rate"] < 250]

    if "calories_consumed" in df.columns:
        df = df[df["calories_consumed"] >= 0]

    if "calories_burned" in df.columns:
        df = df[df["calories_burned"] >= 0]

    # Reset index after cleaning
    df.reset_index(drop=True, inplace=True)

    return df


def validate_health_entry(data: dict) -> dict:
    """Validate and clean a single health entry."""
    cleaned = {}

    if data.get("weight") is not None:
        w = float(data["weight"])
        if 0 < w < 500:
            cleaned["weight"] = round(w, 1)

    if data.get("water") is not None:
        w = float(data["water"])
        if 0 <= w <= 20:
            cleaned["water"] = round(w, 2)

    if data.get("sleep") is not None:
        s = float(data["sleep"])
        if 0 <= s <= 24:
            cleaned["sleep"] = round(s, 1)

    if data.get("steps") is not None:
        s = int(data["steps"])
        if s >= 0:
            cleaned["steps"] = s

    if data.get("heart_rate") is not None:
        hr = int(data["heart_rate"])
        if 20 < hr < 250:
            cleaned["heart_rate"] = hr

    if data.get("calories_consumed") is not None:
        c = int(data["calories_consumed"])
        if c >= 0:
            cleaned["calories_consumed"] = c

    if data.get("calories_burned") is not None:
        c = int(data["calories_burned"])
        if c >= 0:
            cleaned["calories_burned"] = c

    if data.get("exercise_minutes") is not None:
        e = int(data["exercise_minutes"])
        if 0 <= e <= 1440:
            cleaned["exercise_minutes"] = e

    # Pass through optional fields
    for field in ["blood_pressure_sys", "blood_pressure_dia", "notes"]:
        if data.get(field) is not None:
            cleaned[field] = data[field]

    return cleaned
