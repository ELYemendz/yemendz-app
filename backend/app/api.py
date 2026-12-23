from fastapi import APIRouter
from pydantic import BaseModel, Field

from .verification import (
    VerificationStatus,
    Evidence,
    create_verification_record,
    format_verification,
)

router = APIRouter(prefix="/api/v1", tags=["Sarh Media"])


class VerificationInput(BaseModel):
    claim: str = Field(min_length=5)
    status: VerificationStatus
    explanation: str
    evidence: list[Evidence] = Field(default_factory=list)
    missing_information: list[str] = Field(default_factory=list)
    conflicting_information: list[str] = Field(default_factory=list)


@router.get("/status")
def application_status():
    return {
        "application": "صرح الإعلام الرقمي",
        "identity": "هوية إعلامية مستقلة",
        "status": "backend_connected",
        "publishing": "manual_approval_required",
    }


@router.post("/verification")
def create_verification(data: VerificationInput):
    record = create_verification_record(
        claim=data.claim,
        status=data.status,
        explanation=data.explanation,
        evidence=data.evidence,
        missing_information=data.missing_information,
        conflicting_information=data.conflicting_information,
    )

    return format_verification(record)


@router.get("/verification/statuses")
def verification_statuses():
    labels = {
        VerificationStatus.VERIFIED: "مدعوم بأدلة",
        VerificationStatus.ATTRIBUTED: "تصريح أو ادعاء منسوب لمصدره",
        VerificationStatus.UNVERIFIED: "لم يتسنَّ التحقق منه",
        VerificationStatus.NEEDS_FOLLOWUP: "يحتاج إلى متابعة",
    }

    return {
        status.value: {"label": label}
        for status, label in labels.items()
    }


@router.get("/editorial/rules")
def editorial_rules():
    return {
        "identity": "هوية إعلامية مستقلة",
        "principles": [
            "نسبة التصريحات إلى مصادرها",
            "الفصل بين الادعاء والواقعة",
            "مقارنة الروايات بمعيار واحد",
            "إظهار المعلومات الناقصة والمتعارضة",
            "عدم النشر دون اعتماد المسؤول التحريري",
        ],
        "automatic_publishing": False,
    }


@router.get("/health")
def api_health():
    return {
        "status": "ok",
        "service": "sarh_media_api",
    }
