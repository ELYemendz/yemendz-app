from datetime import datetime, timezone
from typing import Optional
from pydantic import BaseModel, Field


class EventUpdate(BaseModel):
    """تحديث جديد مرتبط بحدث إخباري."""

    title: str
    description: str = ""
    source_name: str
    source_url: str
    published_at: Optional[datetime] = None
    collected_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )


class NewsEvent(BaseModel):
    """ملف حدث يجمع الأخبار والتطورات المرتبطة به."""

    title: str
    summary: str = ""
    region: Optional[str] = None
    category: str = "other"
    updates: list[EventUpdate] = Field(default_factory=list)
    created_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )


def add_event_update(
    event: NewsEvent,
    update: EventUpdate
) -> NewsEvent:
    """إضافة تطور جديد إلى ملف الحدث."""

    event.updates.append(update)
    event.updates.sort(
        key=lambda item: item.published_at or item.collected_at
    )
    return event


def build_event_timeline(event: NewsEvent) -> list[dict]:
    """إنشاء تسلسل زمني لتطورات الحدث."""

    timeline = []

    for update in event.updates:
        timeline.append({
            "title": update.title,
            "description": update.description,
            "source_name": update.source_name,
            "source_url": update.source_url,
            "published_at": (
                update.published_at or update.collected_at
            ).isoformat()
        })

    return timeline
