from fastapi import APIRouter, HTTPException
from pydantic import BaseModel, Field
from typing import Optional

from app.sources import NewsSource
from app.events import NewsEvent, EventUpdate
from app.comparison import ComparisonRequest
from app.editor import EditorialDraft
from app.verification import (
    VerificationRecord,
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


class EditorialReviewInput(BaseModel):
    title: str
    content: str
    category: str = "خبر عادي"
    sources: list[str] = Field(default_factory=list)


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
    return {
        status.value: {
            "label": {
                VerificationStatus.VERIFIED: "مدعوم بأدلة",
                VerificationStatus.ATTRIBUTED: "تصريح أو ادعاء منسوب لمصدره",
                VerificationStatus.UNVERIFIED: "لم يتسنَّ التحقق منه",
                VerificationStatus.NEEDS_FOLLOWUP: "يحتاج إلى متابعة",
            }[status]
        }
        for status in VerificationStatus
    }


@router.get("/editorial/rules")
def editorial_rules():
    return {
        "identity": "هوية إعلامية مستقلة",
        "principles": [
            "نسبة التصريحات إلى مصادرها",
            "الفصل بين الادعاء والواقعة",
            "مقارنة الروايات بمعيار واحد",
            "عدم اعتبار تكرار الخبر دليلاً على صحته",
            "إظهار المعلومات الناقصة والمتعارضة",
            "عدم النشر دون اعتماد المستخدم",
        ],
        "automatic_publishing": False,
    }


@router.get("/health")
def api_health():
    return {
        "status": "ok",
        "service": "sarh_media_api",
    }
