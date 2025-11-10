"""
Azure AD Token Validation Service
"""

import jwt
import requests
import json
import logging
from typing import Dict, Any, Optional
from functools import lru_cache
from app.config import settings

logger = logging.getLogger(__name__)


class TokenValidationError(Exception):
    """Custom exception for token validation errors"""
    pass


class AzureADTokenValidator:
    """
    Azure AD JWT Token Validator
    
    This class handles the validation of JWT tokens issued by Azure AD,
    including signature verification using Azure's public keys and
    claims validation.
    """
    
    def __init__(self, tenant_id: str, audience: str):
        """
        Initialize the token validator
        
        Args:
            tenant_id: Azure AD tenant ID
            audience: Expected audience (usually the API client ID)
        """
        self.tenant_id = tenant_id
        self.audience = audience
        self.issuer = f"https://login.microsoftonline.com/{tenant_id}/v2.0"
        self.jwks_uri = f"https://login.microsoftonline.com/{tenant_id}/discovery/v2.0/keys"
    
    @lru_cache(maxsize=1)
    def get_jwks(self) -> Dict[str, Any]:
        """
        Fetch and cache the JSON Web Key Set (JWKS) from Azure AD
        
        Returns:
            Dictionary containing the JWKS
            
        Raises:
            TokenValidationError: If JWKS cannot be retrieved
        """
        try:
            logger.info(f"Fetching JWKS from {self.jwks_uri}")
            response = requests.get(self.jwks_uri, timeout=10)
            response.raise_for_status()
            return response.json()
        except requests.RequestException as e:
            logger.error(f"Failed to fetch JWKS: {e}")
            raise TokenValidationError(f"Failed to fetch JWKS: {e}")
    
    def get_signing_key(self, kid: str):
        """
        Get the signing key for a specific key ID
        
        Args:
            kid: Key ID from the JWT header
            
        Returns:
            The RSA public key for signature verification
            
        Raises:
            TokenValidationError: If the key is not found
        """
        jwks = self.get_jwks()
        
        for key in jwks.get('keys', []):
            if key.get('kid') == kid:
                return jwt.algorithms.RSAAlgorithm.from_jwk(json.dumps(key))
        
        raise TokenValidationError(f"Signing key with kid '{kid}' not found")
    
    def validate_token(self, token: str) -> Dict[str, Any]:
        """
        Validate a JWT token from Azure AD (ID Token from Easy Auth)
        
        Args:
            token: The JWT token to validate
            
        Returns:
            Dictionary containing the validated token claims
            
        Raises:
            TokenValidationError: If token validation fails
        """
        try:
            unverified_header = jwt.get_unverified_header(token)
            kid = unverified_header.get('kid')
            
            if not kid:
                raise TokenValidationError("Token missing 'kid' in header")
            
            signing_key = self.get_signing_key(kid)
            
            decoded_unverified = jwt.decode(token, options={"verify_signature": False})
            actual_issuer = decoded_unverified.get('iss')
            token_appid = decoded_unverified.get('appid')
            
            logger.info(f"Token issuer: {actual_issuer}")
            logger.info(f"Token appid: {token_appid}")
            
            decoded_token = jwt.decode(
                token,
                signing_key,
                algorithms=['RS256'],
                options={
                    'verify_signature': True,
                    'verify_aud': False,
                    'verify_iss': False,
                    'verify_exp': True,
                    'verify_nbf': True,
                    'verify_iat': True,
                }
            )

            valid_issuers = [
                f"https://login.microsoftonline.com/{self.tenant_id}/v2.0",
                f"https://sts.windows.net/{self.tenant_id}/",
                f"https://login.microsoftonline.com/{self.tenant_id}/"
            ]
            
            if actual_issuer not in valid_issuers:
                raise TokenValidationError(f"Invalid issuer: {actual_issuer}")
            
            if token_appid and token_appid != self.audience:
                raise TokenValidationError(
                    f"Token is for application {token_appid}, not {self.audience}"
                )
            
            logger.info(f"Token validated successfully for user: {decoded_token.get('preferred_username', 'unknown')}")
            return decoded_token
            
        except jwt.ExpiredSignatureError:
            raise TokenValidationError("Token has expired")
        except jwt.InvalidSignatureError:
            raise TokenValidationError("Invalid signature")
        except jwt.InvalidTokenError as e:
            raise TokenValidationError(f"Invalid token: {e}")
        except Exception as e:
            logger.error(f"Unexpected error during token validation: {e}")
            raise TokenValidationError(f"Token validation failed: {e}")
    
    def extract_user_info(self, claims: Dict[str, Any]) -> Dict[str, Any]:
        """Extract user information from validated claims"""
        return {
            'user_id': claims.get('oid'),
            'username': claims.get('preferred_username'),
            'name': claims.get('name'),
            'email': claims.get('email', claims.get('upn')),
            'tenant_id': claims.get('tid'),
            'app_id': claims.get('aud'),
            'scopes': claims.get('scp', '').split(' ') if claims.get('scp') else [],
            'roles': claims.get('roles', []),
            'groups': claims.get('groups', []),
            'issued_at': claims.get('iat'),
            'expires_at': claims.get('exp'),
        }
    
    def has_required_role(self, claims: Dict[str, Any], required_role: str) -> bool:
        """Check if the token has a required role"""
        roles = claims.get('roles', [])
        return required_role in roles
    
    def is_member_of_group(self, claims: Dict[str, Any], group_id: str) -> bool:
        """Check if the user is a member of a specific group"""
        groups = claims.get('groups', [])
        return group_id in groups


# Initialize validator
validator = AzureADTokenValidator(settings.tenant_id, settings.frontend_app_id)
