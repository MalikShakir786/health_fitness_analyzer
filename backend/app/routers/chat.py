"""AI Chat API router."""

from fastapi import APIRouter, Depends
from pydantic import BaseModel
from sqlalchemy.orm import Session

from app.database import get_db
from app.models.user import User
from app.utils.auth import get_current_user
from app.services.ai_assistant import chat_with_ai

router = APIRouter(prefix="/chat", tags=["AI Chat"])


class ChatRequest(BaseModel):
    """Chat request schema."""
    question: str


class ChatResponse(BaseModel):
    """Chat response schema."""
    question: str
    answer: str


@router.post("/", response_model=ChatResponse)
async def ask_ai(
    data: ChatRequest,
    current_user: User = Depends(get_current_user),
    db: Session = Depends(get_db),
):
    """Ask the AI assistant a health/fitness question."""
    answer = await chat_with_ai(db, current_user, data.question)
    return ChatResponse(question=data.question, answer=answer)
