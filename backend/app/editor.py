from typing import Optional
from pydantic import BaseModel, Field


class EditorialDraft(BaseModel):
    """مسودة خبرية لمنصة صرح الإعلام الرقمي."""

    title: str
    content: str
    category: str = "خبر عادي"
    region: Optional[str] = None
    sources: list[str] = Field(default_factory=list)
    verified_facts: list[str] = Field(default_factory=list)
    attributed_claims: list[str] = Field(default_factory=list)
    missing_information: list[str] = Field(default_factory=list)
    editorial_notes: list[str] = Field(default_factory=list)
    status: str = "draft"
    requires_approval: bool = True


def create_editorial_draft(
    title: str,
    content: str,
    sources: list[str],
    category: str = "خبر عادي",
    region: Optional[str] = None,
) -> EditorialDraft:
    """إنشاء مسودة أولية دون نشر تلقائي."""

    return EditorialDraft(
        title=title,
        content=content,
        sources=sources,
        category=category,
        region=region,
        status="draft",
        requires_approval=True,
    )


def prepare_for_review(
    draft: EditorialDraft,
    facts: list[str],
    claims: list[str],
    missing: list[str],
    notes: list[str],
) -> EditorialDraft:
    """تجهيز المسودة للمراجعة التحريرية."""

    draft.verified_facts = facts
    draft.attributed_claims = claims
    draft.missing_information = missing
    draft.editorial_notes = notes
    draft.status = "pending_review"
    draft.requires_approval = True

    return draft


def approve_draft(draft: EditorialDraft) -> EditorialDraft:
    """اعتماد المسودة تحريرياً دون تنفيذ النشر."""

    draft.status = "approved"
    draft.requires_approval = False

    return draft
