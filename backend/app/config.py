"""
Application configuration using Pydantic Settings
"""

from pydantic_settings import BaseSettings
from typing import List, Union
from functools import lru_cache


class Settings(BaseSettings):
    """Application settings loaded from environment variables"""
    
    # Application settings
    environment: str = "local"
    debug: bool = False
    host: str = "0.0.0.0"
    port: int = 5000
    
    # Azure AD settings
    tenant_id: str = ""
    frontend_app_id: str = ""
    authorized_group_id: str = ""
    
    # CORS settings - stored as string, parsed to list on demand
    cors_origins: str = "http://localhost:3000,http://localhost:5000"
    
    class Config:
        env_file = ".env"
        env_file_encoding = "utf-8"
        case_sensitive = False
    
    def get_cors_origins(self) -> List[str]:
        """Get CORS origins as list"""
        if isinstance(self.cors_origins, str):
            return [origin.strip() for origin in self.cors_origins.split(",") if origin.strip()]
        return self.cors_origins if isinstance(self.cors_origins, list) else []


# Global settings instance
@lru_cache(maxsize=1)
def get_settings():
    """Get cached settings instance"""
    return Settings()


settings = get_settings()
