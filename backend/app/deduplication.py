import hashlib
import re
import unicodedata
from urllib.parse import urlparse, urlunparse, parse_qsl, urlencode


TRACKING_PARAMETERS = {
    "utm_source",
    "utm_medium",
    "utm_campaign",
    "utm_term",
    "utm_content",
    "fbclid",
    "gclid",
    "ref",
}


def normalize_text(text: str) -> str:
    """تنظيف النص لتسهيل مقارنة العناوين الإخبارية."""

    if not text:
        return ""

    text = unicodedata.normalize("NFKC", text)
    text = re.sub(r"[\u064B-\u065F\u0670]", "", text)
    text = text.replace("أ", "ا").replace("إ", "ا")
    text = text.replace("آ", "ا").replace("ى", "ي")
    text = re.sub(r"[^\w\s]", " ", text)
    text = re.sub(r"\s+", " ", text)

    return text.strip().lower()


def normalize_url(url: str) -> str:
    """إزالة معاملات التتبع من الرابط."""

    if not url:
        return ""

    try:
        parsed = urlparse(url.strip())

        query = [
            (key, value)
            for key, value in parse_qsl(parsed.query)
            if key.lower() not in TRACKING_PARAMETERS
        ]

        return urlunparse((
            parsed.scheme.lower(),
            parsed.netloc.lower(),
            parsed.path.rstrip("/"),
            "",
            urlencode(query),
            ""
        ))

    except Exception:
        return url.strip()


def generate_article_hash(title: str, url: str = "") -> str:
    """إنشاء بصمة رقمية للخبر."""

    normalized_title = normalize_text(title)
    normalized_link = normalize_url(url)

    content = normalized_link or normalized_title

    return hashlib.sha256(
        content.encode("utf-8")
    ).hexdigest()


def is_duplicate(
    article: dict,
    existing_hashes: set[str]
) -> bool:
    """التحقق مما إذا كان الخبر موجوداً مسبقاً."""

    fingerprint = generate_article_hash(
        article.get("title", ""),
        article.get("link", "")
    )

    return fingerprint in existing_hashes


def remove_duplicates(articles: list[dict]) -> list[dict]:
    """إزالة التكرار اعتماداً على بصمة الرابط أو العنوان."""

    unique_articles = []
    seen_hashes = set()

    for article in articles:
        fingerprint = generate_article_hash(
            article.get("title", ""),
            article.get("link", "")
        )

        if fingerprint in seen_hashes:
            continue

        seen_hashes.add(fingerprint)
        unique_articles.append(article)

    return unique_articles
