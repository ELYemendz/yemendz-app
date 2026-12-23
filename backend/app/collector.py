import asyncio
import feedparser
import httpx

from datetime import datetime, timezone
from typing import Optional


USER_AGENT = "SarhMediaDigital/0.1"


async def fetch_rss_feed(feed_url: str) -> dict:
    """جلب الأخبار من موجز RSS وإرجاع المواد المستخرجة."""

    try:
        async with httpx.AsyncClient(
            timeout=20,
            follow_redirects=True,
            headers={"User-Agent": USER_AGENT}
        ) as client:

            response = await client.get(feed_url)
            response.raise_for_status()

        parsed = feedparser.parse(response.text)
        articles = []

        for entry in parsed.entries:
            published = entry.get("published", "")

            articles.append({
                "title": entry.get("title", ""),
                "link": entry.get("link", ""),
                "summary": entry.get("summary", ""),
                "published": published,
                "source_feed": feed_url,
                "collected_at": datetime.now(
                    timezone.utc
                ).isoformat()
            })

        return {
            "success": True,
            "source": feed_url,
            "count": len(articles),
            "articles": articles
        }

    except Exception as error:
        return {
            "success": False,
            "source": feed_url,
            "count": 0,
            "articles": [],
            "error": str(error)
        }


async def collect_from_sources(source_urls: list[str]) -> dict:
    """جمع الأخبار من مجموعة مصادر RSS."""

    tasks = [
        fetch_rss_feed(url)
        for url in source_urls
    ]

    results = await asyncio.gather(*tasks)

    all_articles = []

    for result in results:
        all_articles.extend(result.get("articles", []))

    return {
        "sources_checked": len(source_urls),
        "articles_collected": len(all_articles),
        "results": results,
        "articles": all_articles
    }
