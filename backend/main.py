from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware

app = FastAPI(
    title="صرح الإعلام الرقمي",
    description="منصة إعلامية مستقلة للرصد والتحرير والتوثيق الإخباري",
    version="0.1.0"
)

# السماح للتطبيق بالتواصل مع الخادم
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
        "message": "الخادم يعمل بنجاح",
        "version": "0.1.0"
    }


@app.get("/health")
def health():
    return {
        "status": "ok",
        "service": "sarh-media-backend"
    }


@app.get("/api/v1/status")
def api_status():
    return {
        "project": "صرح الإعلام الرقمي",
        "server": "online",
        "monitoring": "not_configured",
        "publishing": "requires_admin_approval"
    }
