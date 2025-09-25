"""
Unified FastAPI Backend for FRA Sentinel System
Integrates vasan/ (patta extraction/verification + scheme suggestion) and kissan/ (other functionalities)
"""

from fastapi import FastAPI, HTTPException
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
import logging
import os
import sys
from typing import Dict, Any

# Configure logging
logging.basicConfig(level=logging.INFO)
logger = logging.getLogger(__name__)

# Create FastAPI app
app = FastAPI(
    title="FRA Sentinel API",
    description="Unified API for Forest Rights Act Sentinel System",
    version="1.0.0",
    docs_url="/docs",
    redoc_url="/redoc"
)

# Add CORS middleware
app.add_middleware(
    CORSMiddleware,
    allow_origins=["*"],  # Configure appropriately for production
    allow_credentials=True,
    allow_methods=["*"],
    allow_headers=["*"],
)

# Add project root to Python path
PROJECT_ROOT = os.path.dirname(os.path.abspath(__file__))
if PROJECT_ROOT not in sys.path:
    sys.path.append(PROJECT_ROOT)

# Import routers from vasan module
try:
    from vasan.digitization.patta_module import router as patta_router
    from vasan.digitization.scheme_module import router as scheme_router
    VASAN_MODULES_AVAILABLE = True
    logger.info("✅ Vasan modules loaded successfully")
except ImportError as e:
    logger.warning(f"⚠️ Vasan modules not available: {e}")
    VASAN_MODULES_AVAILABLE = False

# Import routers from kissan module
try:
    # Add kissan FRA-SENTINEL to path for imports
    kissan_path = os.path.join(PROJECT_ROOT, 'kissan', 'FRA-SENTINEL')
    if kissan_path not in sys.path:
        sys.path.append(kissan_path)
    
    from webgis.api.patta_api import patta_bp
    from webgis.app import app as kissan_app
    KISSAN_MODULES_AVAILABLE = True
    logger.info("✅ Kissan modules loaded successfully")
except ImportError as e:
    logger.warning(f"⚠️ Kissan modules not available: {e}")
    KISSAN_MODULES_AVAILABLE = False

# Include routers with proper prefixes
if VASAN_MODULES_AVAILABLE:
    app.include_router(patta_router, prefix="/vasan/patta", tags=["Vasan - Patta Extraction"])
    app.include_router(scheme_router, prefix="/vasan/scheme", tags=["Vasan - Scheme Suggestion"])

if KISSAN_MODULES_AVAILABLE:
    # Convert Flask blueprint to FastAPI router
    from fastapi import APIRouter
    kissan_router = APIRouter()
    
    # Add Kissan endpoints
    @kissan_router.get("/health")
    async def kissan_health():
        return {"status": "healthy", "module": "kissan"}
    
    app.include_router(kissan_router, prefix="/kissan", tags=["Kissan - FRA Sentinel"])

# Root endpoint
@app.get("/")
async def root():
    """Root endpoint with system status"""
    return {
        "message": "FRA Sentinel API - Unified Backend",
        "version": "1.0.0",
        "modules": {
            "vasan": "available" if VASAN_MODULES_AVAILABLE else "unavailable",
            "kissan": "available" if KISSAN_MODULES_AVAILABLE else "unavailable"
        },
        "endpoints": {
            "vasan_patta": "/vasan/patta",
            "vasan_scheme": "/vasan/scheme",
            "kissan": "/kissan",
            "docs": "/docs",
            "redoc": "/redoc"
        }
    }

# Health check endpoint
@app.get("/health")
async def health_check():
    """System health check"""
    return {
        "status": "healthy",
        "timestamp": "2025-01-16T12:00:00Z",
        "modules": {
            "vasan": VASAN_MODULES_AVAILABLE,
            "kissan": KISSAN_MODULES_AVAILABLE
        }
    }

# Error handlers
@app.exception_handler(HTTPException)
async def http_exception_handler(request, exc):
    return JSONResponse(
        status_code=exc.status_code,
        content={"error": exc.detail, "status_code": exc.status_code}
    )

@app.exception_handler(Exception)
async def general_exception_handler(request, exc):
    logger.error(f"Unhandled exception: {exc}")
    return JSONResponse(
        status_code=500,
        content={"error": "Internal server error", "detail": str(exc)}
    )

if __name__ == "__main__":
    import uvicorn
    uvicorn.run(app, host="0.0.0.0", port=8000, reload=True)
