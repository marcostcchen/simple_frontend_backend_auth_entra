"""
Health check routes
"""

from fastapi import APIRouter
from app.models.schemas import HealthResponse

router = APIRouter()


@router.get("/health", response_model=HealthResponse)
async def health_check():
    """
    Health check endpoint - no authentication required
    
    Returns:
        HealthResponse: Status information
    """
    return HealthResponse(
        status="healthy",
        message="Backend API is running"
    )
