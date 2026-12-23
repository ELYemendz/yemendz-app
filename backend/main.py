from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

from backend.app.api import router as api_router


app = FastAPI(
    title="صرح الإعلام الرقمي",
    description="منصة إعلامية مستقلة للرصد والتحرير والتوثيق الإخباري",
    version="0.2.0",
)

app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)


@app.get("/")
def home():
    return {
        "project": "صرح الإعلام الرقمي",
        "identity": "هوية إعلامية مستقلة",
        "message": "الخادم يعمل",
        "version": "0.2.0",
    }


@app.get("/health")
def health():
    return {
        "status": "ok",
        "service": "sarh-media-backend",
    }


app.include_router(api_router)
