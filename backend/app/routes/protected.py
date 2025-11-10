"""
Protected routes requiring group membership
"""

from fastapi import APIRouter, Depends
from datetime import datetime

from app.security.dependencies import require_group_membership
from app.models.schemas import TestResponse

router = APIRouter()


@router.get("/test", response_model=TestResponse)
async def test_endpoint(claims: dict = Depends(require_group_membership)):
    """
    Test endpoint - requires valid token AND group membership
    
    Requires:
        - Valid Bearer token in Authorization header
        - User must be member of authorized group
    
    Returns:
        TestResponse: Test message and metadata
    """
    return TestResponse(
        message="Backend is working!",
        timestamp=datetime.now(),
        authenticated=True,
        authorized=True
    )
