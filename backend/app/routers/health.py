"""Health log API router."""

from fastapi import APIRouter, Depends, HTTPException, UploadFile, File, Query, status
from sqlalchemy.orm import Session
from datetime import date, timedelta
from typing import Optional

from app.database import get_db
from app.models.user import User
from app.models.health_log import HealthLog
from app.schemas.health import HealthLogCreate, HealthLogUpdate, HealthLogResponse
from app.utils.auth import get_current_user
from app.utils.data_cleaning import clean_health_csv, validate_health_entry

router = APIRouter(prefix="/health", tags=["Health"])


@router.post("/add", response_model=HealthLogResponse, status_code=status.HTTP_201_CREATED)
def add_health_entry(
    data: HealthLogCreate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Add a new daily health log entry."""
    # Validate and clean the data
    entry_data = data.model_dump(exclude_none=True)
    cleaned = validate_health_entry(entry_data)

    log = HealthLog(
        user_id=current_user.id,
        date=data.date or date.today(),
        **cleaned,
    )
    db.add(log)
    db.commit()
    db.refresh(log)
    return HealthLogResponse.model_validate(log)


@router.get("/history", response_model=list[HealthLogResponse])
def get_health_history(
    start_date: Optional[date] = Query(None, description="Start date filter"),
    end_date: Optional[date] = Query(None, description="End date filter"),
    limit: int = Query(100, ge=1, le=500),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Get health log history with optional date filters."""
    query = db.query(HealthLog).filter(HealthLog.user_id == current_user.id)

    if start_date:
        query = query.filter(HealthLog.date >= start_date)
    if end_date:
        query = query.filter(HealthLog.date <= end_date)

    logs = query.order_by(HealthLog.date.desc()).limit(limit).all()
    return [HealthLogResponse.model_validate(log) for log in logs]


@router.put("/update/{log_id}", response_model=HealthLogResponse)
def update_health_entry(
    log_id: int,
    data: HealthLogUpdate,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Update an existing health log entry."""
    log = (
        db.query(HealthLog)
        .filter(HealthLog.id == log_id, HealthLog.user_id == current_user.id)
        .first()
    )
    if not log:
        raise HTTPException(status_code=404, detail="Health log not found")

    update_data = data.model_dump(exclude_none=True)
    cleaned = validate_health_entry(update_data)

    for key, value in cleaned.items():
        setattr(log, key, value)

    db.commit()
    db.refresh(log)
    return HealthLogResponse.model_validate(log)


@router.delete("/delete/{log_id}", status_code=status.HTTP_204_NO_CONTENT)
def delete_health_entry(
    log_id: int,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Delete a health log entry."""
    log = (
        db.query(HealthLog)
        .filter(HealthLog.id == log_id, HealthLog.user_id == current_user.id)
        .first()
    )
    if not log:
        raise HTTPException(status_code=404, detail="Health log not found")

    db.delete(log)
    db.commit()


@router.post("/upload-csv", response_model=dict)
async def upload_csv(
    file: UploadFile = File(...),
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Upload a CSV file of health data. The data will be cleaned and stored."""
    if not file.filename.endswith(".csv"):
        raise HTTPException(status_code=400, detail="Only CSV files are accepted")

    content = await file.read()
    csv_string = content.decode("utf-8")

    # Clean the data using Pandas
    df = clean_health_csv(csv_string)

    # Map DataFrame columns to HealthLog fields
    column_mapping = {
        "weight": "weight",
        "water": "water",
        "sleep": "sleep",
        "steps": "steps",
        "calories_consumed": "calories_consumed",
        "calories": "calories_consumed",
        "calories_burned": "calories_burned",
        "heart_rate": "heart_rate",
        "exercise_minutes": "exercise_minutes",
        "exercise": "exercise_minutes",
    }

    entries_added = 0
    for _, row in df.iterrows():
        log_data = {"user_id": current_user.id}

        # Parse date
        date_cols = [c for c in df.columns if "date" in c.lower()]
        if date_cols:
            log_data["date"] = row[date_cols[0]].date()
        else:
            log_data["date"] = date.today()

        # Map other columns
        for csv_col, db_col in column_mapping.items():
            if csv_col in df.columns and not pd.isna(row.get(csv_col)):
                log_data[db_col] = row[csv_col]

        log = HealthLog(**log_data)
        db.add(log)
        entries_added += 1

    db.commit()

    return {
        "message": f"Successfully imported {entries_added} entries",
        "entries_added": entries_added,
        "rows_cleaned": len(df),
    }
