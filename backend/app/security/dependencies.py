"""
Security dependencies for FastAPI
"""

from fastapi import Depends, HTTPException, status
from fastapi.security import HTTPBearer, HTTPAuthorizationCredentials
import logging
from typing import Optional

from app.services.token_validator import validator, TokenValidationError
from app.config import settings

logger = logging.getLogger(__name__)
security = HTTPBearer()


async def get_token_claims(credentials: HTTPAuthorizationCredentials = Depends(security)):
    """
    Dependency to extract and validate Bearer token
    
    Args:
        credentials: HTTP Bearer credentials from the request
        
    Returns:
        Dictionary containing validated token claims
        
    Raises:
        HTTPException: If token is invalid or missing
    """
    try:
        token = credentials.credentials
        claims = validator.validate_token(token)
        return claims
    except TokenValidationError as e:
        logger.warning(f"Token validation failed: {e}")
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail=str(e),
            headers={"WWW-Authenticate": "Bearer"},
        )


async def require_group_membership(
    claims: dict = Depends(get_token_claims),
    group_id: Optional[str] = None
):
    """
    Dependency to require group membership
    
    Args:
        claims: Validated token claims
        group_id: Azure AD group ID. If None, uses AUTHORIZED_GROUP_ID from config
        
    Returns:
        Dictionary containing validated token claims
        
    Raises:
        HTTPException: If user is not member of required group
    """
    target_group_id = group_id or settings.authorized_group_id
    
    if not target_group_id:
        logger.error("No group ID specified for authorization")
        raise HTTPException(
            status_code=status.HTTP_500_INTERNAL_SERVER_ERROR,
            detail="Authorization configuration error"
        )
    
    if not validator.is_member_of_group(claims, target_group_id):
        user_email = claims.get('preferred_username', claims.get('email', 'unknown'))
        user_groups = claims.get('groups', [])
        logger.warning(
            f"User {user_email} not authorized - not member of group {target_group_id}. "
            f"User groups: {user_groups}"
        )
        raise HTTPException(
            status_code=status.HTTP_403_FORBIDDEN,
            detail="You are not authorized to access this resource"
        )
    
    return claims
