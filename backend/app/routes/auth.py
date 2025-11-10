"""
Authentication and user info routes
"""

from fastapi import APIRouter, Depends
from datetime import datetime

from app.security.dependencies import get_token_claims
from app.services.token_validator import validator
from app.models.schemas import (
    UserInfoResponse, 
    UserGroupsResponse, 
    UserInfo, 
    TokenInfo
)
from app.config import settings

router = APIRouter()


@router.get("/userinfo", response_model=UserInfoResponse)
async def get_user_info(claims: dict = Depends(get_token_claims)):
    """
    Get user information from validated ID token
    
    Requires:
        - Valid Bearer token in Authorization header
    
    Returns:
        UserInfoResponse: User information and token metadata
    """
    user_info_dict = validator.extract_user_info(claims)
    
    user_info = UserInfo(
        name=user_info_dict.get('name', 'Unknown'),
        user_id=user_info_dict.get('user_id', 'Unknown'),
        username=user_info_dict.get('username', 'Unknown'),
        email=user_info_dict.get('email', None),
        tenant_id=user_info_dict.get('tenant_id'),
        roles=user_info_dict.get('roles', []),
        groups=user_info_dict.get('groups', []),
    )
    
    token_info = TokenInfo(
        issued_at=user_info_dict.get('issued_at'),
        expires_at=user_info_dict.get('expires_at'),
        audience=user_info_dict.get('app_id'),
    )
    
    return UserInfoResponse(
        authenticated=True,
        user=user_info,
        token_info=token_info
    )


@router.get("/groups", response_model=UserGroupsResponse)
async def get_user_groups(claims: dict = Depends(get_token_claims)):
    """
    Get user's group memberships - for debugging authorization
    
    Requires:
        - Valid Bearer token in Authorization header
    
    Returns:
        UserGroupsResponse: User's groups and authorization status
    """
    groups = claims.get('groups', [])
    user_email = claims.get('preferred_username', claims.get('email', 'unknown'))
    
    return UserGroupsResponse(
        user=user_email,
        groups=groups,
        authorized_group_id=settings.authorized_group_id or None,
        is_authorized=settings.authorized_group_id in groups if settings.authorized_group_id else False,
    )
