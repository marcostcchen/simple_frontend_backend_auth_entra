"""
Pydantic models for request/response validation
"""

from pydantic import BaseModel
from typing import List, Optional, Dict, Any
from datetime import datetime


class UserInfo(BaseModel):
    """User information extracted from token claims"""
    name: str
    user_id: str
    username: str
    email: Optional[str] = None
    tenant_id: Optional[str] = None
    roles: List[str] = []
    groups: List[str] = []


class TokenInfo(BaseModel):
    """Token metadata"""
    issued_at: Optional[int] = None
    expires_at: Optional[int] = None
    audience: Optional[str] = None
    token_type: str = "ID Token"


class HealthResponse(BaseModel):
    """Health check response"""
    status: str
    message: str


class TestResponse(BaseModel):
    """Test endpoint response"""
    message: str
    timestamp: datetime
    authenticated: bool
    authorized: bool


class UserInfoResponse(BaseModel):
    """User information response"""
    authenticated: bool
    user: UserInfo
    token_info: TokenInfo


class UserGroupsResponse(BaseModel):
    """User groups response"""
    user: str
    groups: List[str]
    authorized_group_id: Optional[str] = None
    is_authorized: bool


class ErrorResponse(BaseModel):
    """Error response"""
    error: str
    detail: Optional[str] = None
    status_code: int
