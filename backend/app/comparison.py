from datetime import datetime, timezone
from typing import Optional
from pydantic import BaseModel, Field


class SourceStatement(BaseModel):
    """رواية أو تصريح من مصدر محدد."""

    source_name: str
    source_type: str = "unknown"
    speaker: Optional[str] = None
    statement: str
    source_url: str
    published_at: Optional[datetime] = None


class ComparisonResult(BaseModel):
    """نتيجة مقارنة الروايات حول حدث واحد."""

    event_title: str
    statements: list[SourceStatement] = Field(default_factory=list)
    common_points: list[str] = Field(default_factory=list)
    differences: list[str] = Field(default_factory=list)
    unverified_claims: list[str] = Field(default_factory=list)
    missing_information: list[str] = Field(default_factory=list)
    prepared_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )


def add_statement(
    comparison: ComparisonResult,
    statement: SourceStatement
) -> ComparisonResult:
    """إضافة رواية جديدة إلى المقارنة."""

    comparison.statements.append(statement)
    return comparison


def build_comparison(comparison: ComparisonResult) -> dict:
    """
    إعداد عرض منظم للروايات.
    لا يصدر حكماً تلقائياً بصحة أي رواية.
    """

    statements = []

    for item in comparison.statements:
        statements.append({
            "source_name": item.source_name,
            "source_type": item.source_type,
            "speaker": item.speaker,
            "statement": item.statement,
            "source_url": item.source_url,
            "published_at": (
                item.published_at.isoformat()
                if item.published_at else None
            )
        })

    return {
        "event_title": comparison.event_title,
        "statements": statements,
        "common_points": comparison.common_points,
        "differences": comparison.differences,
        "unverified_claims": comparison.unverified_claims,
        "missing_information": comparison.missing_information,
        "prepared_at": comparison.prepared_at.isoformat(),
        "editorial_note": (
            "تُعرض الروايات منسوبة إلى مصادرها، "
            "ولا تعني المقارنة إثبات صحة أي ادعاء."
        )
    }
