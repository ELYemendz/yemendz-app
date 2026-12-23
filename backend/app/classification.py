import re
from typing import Optional


NEWS_CATEGORIES = {
    "urgent": "عاجل",
    "politics": "سياسة",
    "military": "عسكري",
    "security": "أمني",
    "economy": "اقتصاد",
    "local": "محلي",
    "international": "دولي",
    "humanitarian": "إنساني",
    "technology": "تقنية",
    "sports": "رياضة",
    "other": "أخبار متنوعة",
}


REGIONS = {
    "yemen": [
        "اليمن", "صنعاء", "عدن", "تعز", "مأرب",
        "الحديدة", "صعدة", "حضرموت", "شبوة",
        "المهرة", "الجوف", "إب", "لحج", "الضالع"
    ],
    "gulf": [
        "السعودية", "الإمارات", "قطر", "الكويت",
        "البحرين", "عمان", "الخليج"
    ],
    "middle_east": [
        "فلسطين", "غزة", "إسرائيل", "لبنان",
        "سوريا", "العراق", "الأردن", "إيران"
    ],
    "international": [
        "أمريكا", "الولايات المتحدة", "روسيا",
        "أوكرانيا", "الصين", "أوروبا", "أفريقيا"
    ],
}


CATEGORY_KEYWORDS = {
    "politics": ["حكومة", "رئيس", "وزير", "برلمان", "سياسي", "انتخابات"],
    "military": ["قوات", "جيش", "عسكري", "غارة", "صاروخ", "اشتباكات"],
    "security": ["أمن", "شرطة", "اعتقال", "مسلحون", "تحقيق"],
    "economy": ["اقتصاد", "أسعار", "عملة", "نفط", "تجارة", "بنك"],
    "humanitarian": ["نازحون", "مساعدات", "ضحايا", "جرحى", "مدنيون"],
    "technology": ["تقنية", "ذكاء اصطناعي", "إنترنت", "تكنولوجيا"],
    "sports": ["كرة القدم", "مباراة", "دوري", "بطولة", "منتخب"],
}


def detect_region(text: str) -> Optional[str]:
    """تحديد المنطقة الجغرافية المذكورة في الخبر."""

    text = text.lower()

    for region, locations in REGIONS.items():
        if any(location in text for location in locations):
            return region

    return None


def classify_category(text: str) -> str:
    """تصنيف الخبر حسب الكلمات المفتاحية."""

    text = text.lower()

    for category, keywords in CATEGORY_KEYWORDS.items():
        if any(keyword in text for keyword in keywords):
            return category

    return "other"


def classify_article(article: dict) -> dict:
    """إضافة التصنيف والمنطقة إلى بيانات الخبر."""

    title = article.get("title", "")
    summary = article.get("summary", "")
    text = f"{title} {summary}"

    result = article.copy()

    result["category"] = classify_category(text)
    result["category_label"] = NEWS_CATEGORIES[
        result["category"]
    ]
    result["region"] = detect_region(text)

    return result


def classify_articles(articles: list[dict]) -> list[dict]:
    """تصنيف مجموعة من الأخبار."""

    return [
        classify_article(article)
        for article in articles
    ]
