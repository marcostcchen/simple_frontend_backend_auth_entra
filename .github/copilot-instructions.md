# Project Instructions: Frontend-Backend Authentication POC

## Project Overview

This is a Proof of Concept (POC) demonstrating **authentication and authorization** using **Microsoft Entra ID (Azure AD) Groups**. The solution consists of a React frontend and FastAPI backend with group-based access control.

## Architecture

### Frontend
- **Framework**: React with Express.js server
- **Authentication**: Azure App Service Easy Auth
- **Token Flow**: Retrieves ID tokens from `/.auth/me` endpoint and passes to backend

### Backend
- **Framework**: FastAPI (Python)
- **Authentication**: JWT token validation using Azure AD public keys
- **Authorization**: Group-based access control via Entra ID security groups

## Key Concepts

### Authentication vs Authorization
- **Authentication**: Verifies "Who are you?" (valid Azure AD user)
- **Authorization**: Verifies "Are you allowed here?" (member of specific group)

### Token Type: ID Token (Not Access Token)
This solution uses **ID tokens** from Azure Easy Auth, not access tokens:
- ID tokens contain user identity (email, name, groups, roles)
- Audience is typically Microsoft Graph
- Backend validates signature and checks group membership

## Project Structure

```
backend/
├── main.py                          # FastAPI entry point
├── .env                             # Configuration (keep secure!)
├── app/
│   ├── config.py                   # Environment variable settings
│   ├── routes/
│   │   ├── health.py               # Public health check
│   │   ├── auth.py                 # User info endpoints (auth only)
│   │   └── protected.py            # Protected endpoints (auth + group)
│   ├── security/
│   │   └── dependencies.py         # Authentication/authorization dependencies
│   ├── services/
│   │   └── token_validator.py     # Azure AD JWT validation
│   ├── models/
│   │   └── schemas.py              # Pydantic request/response models
│   └── middleware/
│       └── error_handler.py        # Global exception handling

frontend/
├── src/                            # React components
├── build/                          # Production build
├── server.js                       # Express server for deployment
└── public/                         # Static assets
```

## Authentication Flow

1. User accesses frontend → Azure Easy Auth authenticates
2. Frontend calls `/.auth/me` to get ID token
3. Frontend sends request to backend with `Authorization: Bearer <id_token>`
4. Backend validates token:
   - Fetches Azure AD public keys (JWKS)
   - Verifies signature using RSA
   - Checks issuer, expiration, and app ID
5. Backend checks group membership for protected endpoints
6. Returns response or 403 Forbidden

## Authorization Levels

### Public Endpoints
- `/api/health` - No authentication required

### Authenticated Endpoints (Token Required)
- `/api/userinfo` - Returns user information from token
- `/api/groups` - Returns user's group memberships (for debugging)

Uses dependency: `Depends(get_token_claims)`

### Protected Endpoints (Token + Group Required)
- `/api/test` - Requires membership in `AUTHORIZED_GROUP_ID`

Uses dependency: `Depends(require_group_membership)`

## Configuration

### Required Environment Variables (.env)

```env
# Azure AD Configuration
TENANT_ID=<your-tenant-id>
FRONTEND_APP_ID=<your-app-registration-id>
AUTHORIZED_GROUP_ID=<security-group-id>

# Application Settings
ENVIRONMENT=local
HOST=0.0.0.0
PORT=5000

# CORS (comma-separated)
CORS_ORIGINS=http://localhost:3000,http://localhost:5000
```

### Azure AD Setup Required

1. **App Registration**: Register frontend app in Azure AD
2. **Token Configuration**: Include groups claim in ID tokens
3. **Security Group**: Create Entra ID security group for authorization
4. **Group Assignment**: Add authorized users to the group

See `AUTHORIZATION_SETUP.md` for detailed steps.

## Dependency Injection Pattern

FastAPI uses `Depends()` for dependency injection:

```python
# Layer 1: Extract token from Authorization header
security = HTTPBearer()

# Layer 2: Validate token and extract claims
async def get_token_claims(credentials = Depends(security)):
    return validator.validate_token(credentials.credentials)

# Layer 3: Check group membership
async def require_group_membership(claims = Depends(get_token_claims)):
    if not validator.is_member_of_group(claims, group_id):
        raise HTTPException(403)
    return claims

# Endpoint uses dependencies
@router.get("/protected")
async def protected_route(claims = Depends(require_group_membership)):
    return {"message": "authorized"}
```

Dependencies execute in order: security → get_token_claims → require_group_membership → endpoint

## Adding New Endpoints

### Public Endpoint
```python
# app/routes/health.py
@router.get("/public")
async def public_endpoint():
    return {"message": "Anyone can see this"}
```

### Authenticated Endpoint (Token Only)
```python
# app/routes/auth.py
from app.security.dependencies import get_token_claims

@router.get("/user-data")
async def user_data(claims: dict = Depends(get_token_claims)):
    user_email = claims.get('preferred_username')
    return {"user": user_email}
```

### Protected Endpoint (Token + Group)
```python
# app/routes/protected.py
from app.security.dependencies import require_group_membership

@router.get("/admin")
async def admin_only(claims: dict = Depends(require_group_membership)):
    return {"message": "Only authorized group members see this"}
```

## Testing

### Local Testing
```bash
# Backend
cd backend
pip install -r requirements.txt
python main.py
# Access http://localhost:5000/docs for API documentation

# Frontend
cd frontend
npm install
npm start
# Access http://localhost:3000
```

### Test Endpoints with curl
```bash
# Health check (no auth)
curl http://localhost:5000/api/health

# User info (with token)
curl -H "Authorization: Bearer <token>" http://localhost:5000/api/userinfo

# Protected endpoint (with token + group membership)
curl -H "Authorization: Bearer <token>" http://localhost:5000/api/test
```

## Deployment

### GitHub Actions Workflows
- `.github/workflows/deploy-backend.yml` - Backend deployment
- `.github/workflows/deploy-frontend.yml` - Frontend deployment

Both use:
- **Manual trigger** (workflow_dispatch)
- **OIDC authentication** (no stored credentials)
- **Configurable parameters** (app service name, resource group)

### Azure Configuration
1. Set up OIDC federated credentials for GitHub Actions
2. Configure App Service environment variables
3. Set startup command for backend: `uvicorn main:app --host 0.0.0.0 --port 8000`

## Security Best Practices

### Do's ✅
- Store sensitive values in `.env` (never commit to git)
- Use HTTPS in production
- Validate tokens on every request
- Check group membership for sensitive operations
- Use OIDC for CI/CD (no static credentials)
- Cache Azure AD public keys (implemented with `@lru_cache`)

### Don'ts ❌
- Don't trust client-side authentication alone
- Don't commit `.env` files to version control
- Don't skip token signature verification
- Don't use expired or malformed tokens
- Don't hardcode secrets in code

## Troubleshooting

### Token Validation Fails
- Check `TENANT_ID` matches Azure AD tenant
- Verify `FRONTEND_APP_ID` matches app registration
- Ensure token isn't expired
- Check Azure AD public keys are accessible

### Authorization Fails (403)
- Verify user is member of security group
- Check `AUTHORIZED_GROUP_ID` is correct
- Ensure groups claim is included in token (configure in Azure AD)
- Use `/api/groups` endpoint to see user's groups

### CORS Errors
- Add frontend URL to `CORS_ORIGINS` in `.env`
- Verify CORS middleware is configured in `main.py`

## API Documentation

FastAPI automatically generates interactive documentation:
- **Swagger UI**: http://localhost:5000/docs
- **ReDoc**: http://localhost:5000/redoc
- **OpenAPI Schema**: http://localhost:5000/openapi.json

## Code Style Guidelines

- Use **async/await** for all route handlers
- Follow **PEP 8** naming conventions (snake_case for functions/variables)
- Add **docstrings** to all public functions
- Use **Pydantic models** for request/response validation
- Handle exceptions with appropriate **HTTP status codes**
- Log authentication/authorization failures for security auditing

## Extending the Solution

### Adding New Authorization Levels
Create additional dependency functions:

```python
# Check for admin group
async def require_admin_group(claims: dict = Depends(get_token_claims)):
    if not validator.is_member_of_group(claims, settings.admin_group_id):
        raise HTTPException(403)
    return claims

# Check for specific role
async def require_role(claims: dict = Depends(get_token_claims)):
    if not validator.has_required_role(claims, "Admin"):
        raise HTTPException(403)
    return claims
```

### Adding Database Integration
1. Add database dependencies in `app/services/`
2. Create models in `app/models/`
3. Use dependency injection for database sessions
4. Store user preferences, audit logs, etc.

## Important Notes

- This is a **POC** - add additional security layers for production
- Group IDs are Azure AD Object IDs (GUIDs)
- Tokens expire - frontend should handle refresh
- Test with multiple user accounts in different groups
- Monitor authentication logs in Azure AD

## Resources

- [FastAPI Documentation](https://fastapi.tiangolo.com/)
- [Azure AD OAuth 2.0](https://learn.microsoft.com/en-us/azure/active-directory/develop/v2-oauth2-auth-code-flow)
- [Pydantic Settings](https://docs.pydantic.dev/latest/concepts/pydantic_settings/)
- [JWT Validation](https://pyjwt.readthedocs.io/)

## Support

For issues or questions:
1. Check `FASTAPI_REFACTORING.md` for migration details
2. Review `AUTHORIZATION_SETUP.md` for Azure AD configuration
3. Check application logs for detailed error messages
4. Use `/api/groups` endpoint to debug authorization issues
