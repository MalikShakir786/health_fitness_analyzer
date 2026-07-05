"""User Pydantic schemas for request/response validation."""

from pydantic import BaseModel, EmailStr
from typing import Optional


class UserRegister(BaseModel):
    """Schema for user registration."""
    name: str
    email: str
    password: str
    height: Optional[float] = None
    age: Optional[int] = None
    gender: Optional[str] = None


class UserLogin(BaseModel):
    """Schema for user login."""
    email: str
    password: str


class UserResponse(BaseModel):
    """Schema for user response (no password)."""
    id: int
    name: str
    email: str
    height: Optional[float] = None
    age: Optional[int] = None
    gender: Optional[str] = None

    model_config = {"from_attributes": True}


class UserUpdate(BaseModel):
    """Schema for updating user profile."""
    name: Optional[str] = None
    height: Optional[float] = None
    age: Optional[int] = None
    gender: Optional[str] = None


class Token(BaseModel):
    """Schema for JWT token response."""
    access_token: str
    token_type: str = "bearer"
    user: UserResponse
