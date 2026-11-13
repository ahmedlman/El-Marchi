from typing import Literal

from fastapi import APIRouter, Depends
from pydantic import BaseModel, Field

from app.api.deps import get_current_user
from app.models.user import User

router = APIRouter()


class AssistantQuestion(BaseModel):
    message: str = Field(min_length=2, max_length=2000)
    language: Literal["ar", "fr"] = "ar"


@router.post("/chat")
def chat(payload: AssistantQuestion, user: User = Depends(get_current_user)):
    # MVP placeholder: connect an LLM provider here after defining privacy,
    # budget, rate limits, and trusted market-data retrieval.
    return {
        "answer": "AI Agent endpoint is ready. The language-model provider will be connected in the next development step.",
        "language": payload.language,
        "user_id": user.id,
    }
