from enum import Enum
from typing import Optional
from datetime import datetime, timezone

from pydantic import BaseModel, Field, HttpUrl


class VerificationStatus(str, Enum):
    VERIFIED = "verified"
    ATTRIBUTED = "attributed"
    UNVERIFIED = "unverified"
    NEEDS_FOLLOWUP = "needs_followup"


class EvidenceType(str, Enum):
    OFFICIAL_STATEMENT = "official_statement"
    NEWS_REPORT = "news_report"
    DOCUMENT = "document"
    IMAGE = "image"
    VIDEO = "video"
    OTHER = "other"


class Evidence(BaseModel):
    title: str
    source_name: str
    source_url: Optional[HttpUrl] = None
    evidence_type: EvidenceType = EvidenceType.OTHER
    publication_date: Optional[datetime] = None
    description: Optional[str] = None


class VerificationRecord(BaseModel):
    claim: str = Field(min_length=5)
    status: VerificationStatus
    explanation: str
    evidence: list[Evidence] = Field(default_factory=list)
    missing_information: list[str] = Field(default_factory=list)
    conflicting_information: list[str] = Field(default_factory=list)
    reviewed_at: datetime = Field(
        default_factory=lambda: datetime.now(timezone.utc)
    )
    reviewer: str = "Sarh Media Digital"


def create_verification_record(
    claim: str,
    status: VerificationStatus,
    explanation: str,
    evidence: Optional[list[Evidence]] = None,
    missing_information: Optional[list[str]] = None,
    conflicting_information: Optional[list[str]] = None,
) -> VerificationRecord:
    """
    إنشاء سجل توثيق وتقييم للمعلومات والادعاءات.
    """

    return VerificationRecord(
        claim=claim,
        status=status,
        explanation=explanation,
        evidence=evidence or [],
        missing_information=missing_information or [],
        conflicting_information=conflicting_information or [],
    )


def get_status_label(status: VerificationStatus) -> str:
    """
    إرجاع التسمية العربية لحالة التحقق.
    """

    labels = {
        VerificationStatus.VERIFIED: "مدعوم بأدلة",
        VerificationStatus.ATTRIBUTED: "تصريح أو ادعاء منسوب لمصدره",
        VerificationStatus.UNVERIFIED: "لم يتسنَّ التحقق منه",
        VerificationStatus.NEEDS_FOLLOWUP: "يحتاج إلى متابعة",
    }

    return labels[status]


def format_verification(record: VerificationRecord) -> dict:
    """
    تجهيز سجل التحقق للعرض داخل التطبيق.
    """

    return {
        "claim": record.claim,
        "status": record.status.value,
        "status_label": get_status_label(record.status),
        "explanation": record.explanation,
        "evidence": [
            item.model_dump(mode="json")
            for item in record.evidence
        ],
        "missing_information": record.missing_information,
        "conflicting_information": record.conflicting_information,
        "reviewed_at": record.reviewed_at.isoformat(),
        "reviewer": record.reviewer,
    }
