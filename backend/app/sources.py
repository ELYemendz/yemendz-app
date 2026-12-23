from datetime import datetime, timezone
from typing import Optional
from pydantic import BaseModel, HttpUrl, Field


class NewsSource(BaseModel):
    """تعريف مصدر إخباري في منصة صرح الإعلام الرقمي."""

    name: str = Field(..., min_length=2, max_length=200)
    url: HttpUrl
    source_type: str = "unknown"
    country: Optional[str] = None
    language: str = "ar"
    description: Optional[str] = None
    is_active: bool = True
    created_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )


class SourceCreate(BaseModel):
    """البيانات المطلوبة لإضافة مصدر جديد."""

    name: str = Field(..., min_length=2, max_length=200)
    url: HttpUrl
    source_type: str = "unknown"
    country: Optional[str] = None
    language: str = "ar"
    description: Optional[str] = None


# أنواع المصادر المتاحة
SOURCE_TYPES = [
    "official",
    "news_agency",
    "newspaper",
    "television",
    "website",
    "local",
    "open_source",
    "other",
]


def validate_source_type(source_type: str) -> bool:
    """التحقق من نوع المصدر."""
    return source_type in SOURCE_TYPES
