# React + FastAPI with Azure AD Authentication

This project demonstrates a full-stack application with **Microsoft Entra ID (Azure AD)** authentication and group-based authorization:
- **Frontend**: React application with Express.js server (`frontend` folder)
- **Backend**: Python FastAPI with JWT token validation (`backend` folder)
- **Authentication**: Azure App Service Easy Auth with Bearer token flow
- **Authorization**: Azure AD group-based access control

## 🚀 Quick Start

### Local Development

#### Backend (FastAPI)

1. Navigate to the backend folder:
```bash
cd backend
```

2. Create a `.env` file from the example:
```bash
cp .env.example .env
```

3. Configure your Azure AD settings in `.env`:
```env
TENANT_ID=your-tenant-id
FRONTEND_APP_ID=your-app-registration-id
AUTHORIZED_GROUP_ID=your-security-group-id
```

4. Install dependencies:
```bash
pip install -r requirements.txt
```

5. Run the API:
```bash
python main.py
```

Backend will run on `http://localhost:5000`

Visit `http://localhost:5000/docs` for interactive API documentation (Swagger UI)

#### Frontend (React)

1. Navigate to the frontend folder:
```bash
cd frontend
```

2. Create a `.env` file:
```bash
cp .env.example .env
```

3. Install dependencies:
```bash
npm install
```

4. Start the development server:
```bash
npm run dev
```

Frontend will run on `http://localhost:3000`

### 🌐 Azure Deployment

#### Using GitHub Actions (Recommended)

This project includes automated deployment workflows:

1. **Backend Deployment**: `.github/workflows/deploy-backend.yml`
2. **Frontend Deployment**: `.github/workflows/deploy-frontend.yml`

Both workflows use:
- Manual trigger (`workflow_dispatch`)
- OIDC authentication (no stored credentials needed)
- Configurable parameters (app name, resource group, environment)

**Prerequisites:**
- Configure OIDC federated credentials in Azure
- Set up GitHub secrets: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`

**To Deploy:**
1. Go to "Actions" tab in GitHub
2. Select the workflow (Backend or Frontend)
3. Click "Run workflow"
4. Enter your app service name and resource group
5. Click "Run workflow"

#### Manual Deployment

**Deploy Frontend:**
```powershell
cd frontend
.\deploy-final.ps1
```

This script will:
1. Build the React application
2. Create deployment package with Express.js server
3. Install production dependencies
4. Deploy to Azure App Service

**Default Configuration:**
- Resource Group: `rg-wsp-testing`
- App Name: `wsp-frontend`
- Runtime: Node 20 LTS

## 📋 API Endpoints

### Public Endpoints (No Authentication)
- `GET /api/health` - Health check endpoint

### Authenticated Endpoints (Requires Bearer Token)
- `GET /api/userinfo` - Returns user information from validated token
- `GET /api/groups` - Returns user's group memberships (for debugging)

### Protected Endpoints (Requires Token + Group Membership)
- `GET /api/test` - Requires membership in `AUTHORIZED_GROUP_ID`

## 🔐 Authentication & Authorization

### Authentication Flow

1. User accesses frontend → Azure Easy Auth authenticates via Azure AD
2. Frontend retrieves ID token from `/.auth/me` endpoint
3. Frontend sends requests with `Authorization: Bearer <token>` header
4. Backend validates JWT token:
   - Fetches Azure AD public keys (JWKS)
   - Verifies signature using RSA
   - Checks issuer, expiration, and audience
5. Backend checks group membership for protected endpoints
6. Returns response or 403 Forbidden

### Authorization Levels

**Public**: No authentication required
**Authenticated**: Valid token required (any Azure AD user)
**Protected**: Valid token + group membership required

### Key Concepts

- **ID Token vs Access Token**: This solution uses ID tokens from Azure Easy Auth, which contain user identity claims (email, name, groups)
- **Token Validation**: Backend validates tokens server-side using Azure AD public keys
- **Group-Based Authorization**: Access control based on Azure AD security group membership

## 🔧 Configuration

### Backend Environment Variables (.env)

```env
# Azure AD Configuration
TENANT_ID=your-tenant-id-here
FRONTEND_APP_ID=your-app-registration-id
AUTHORIZED_GROUP_ID=your-security-group-id

# Application Settings
ENVIRONMENT=local
HOST=0.0.0.0
PORT=5000

# CORS (comma-separated origins)
CORS_ORIGINS=http://localhost:3000,http://localhost:5000
```

### Frontend Environment Variables (.env)

```env
REACT_APP_API_URL=http://localhost:5000
```

For production:
```env
REACT_APP_API_URL=https://your-backend.azurewebsites.net
```

### Azure AD Setup

1. **App Registration**: Create an App Registration in Azure AD for the frontend
2. **Token Configuration**: Enable "groups" claim in ID tokens
3. **Security Group**: Create an Azure AD security group for authorization
4. **Group Assignment**: Add authorized users to the security group
5. **Easy Auth**: Enable Authentication on both frontend and backend App Services

See `.github/copilot-instructions.md` for detailed setup instructions.

## 📁 Project Structure

```
simple_frontend_backend_auth_entra/
├── .github/
│   ├── workflows/
│   │   ├── deploy-backend.yml      # Backend deployment workflow
│   │   └── deploy-frontend.yml     # Frontend deployment workflow
│   └── copilot-instructions.md     # Detailed project documentation
├── backend/
│   ├── main.py                      # FastAPI entry point
│   ├── requirements.txt             # Python dependencies
│   ├── .env.example                 # Environment variable template
│   └── app/
│       ├── config.py                # Settings management
│       ├── routes/                  # API endpoints
│       │   ├── health.py            # Public health check
│       │   ├── auth.py              # User info endpoints
│       │   └── protected.py         # Protected endpoints
│       ├── security/
│       │   └── dependencies.py      # Auth/authz dependencies
│       ├── services/
│       │   └── token_validator.py  # JWT validation logic
│       ├── models/
│       │   └── schemas.py           # Pydantic models
│       └── middleware/
│           └── error_handler.py     # Exception handling
├── frontend/
│   ├── src/
│   │   ├── App.js                   # Main React component
│   │   ├── App.css                  # Styles
│   │   ├── index.js                 # Entry point
│   │   └── index.css                # Global styles
│   ├── public/
│   ├── server.js                    # Express server for production
│   ├── package.json                 # Node dependencies
│   ├── .env.example                 # Environment variable template
│   ├── deploy-final.ps1             # Deployment script
│   └── README.md                    # Frontend documentation
└── README.md                        # This file
```

## 💡 Key Features

- ✅ FastAPI backend with automatic API documentation
- ✅ JWT token validation using Azure AD public keys
- ✅ Group-based authorization with Azure AD security groups
- ✅ Easy Auth integration for authentication
- ✅ CORS configured for cross-origin requests
- ✅ Comprehensive error handling
- ✅ Pydantic models for request/response validation
- ✅ Responsive React UI with loading states
- ✅ Token introspection and debugging endpoints
- ✅ GitHub Actions workflows for CI/CD
- ✅ Environment-based configuration

## 🧪 Testing

### Local Testing

Once both apps are running locally:

1. Open `http://localhost:3000` in your browser
2. **Check Backend Health** - Public endpoint, no auth required
3. **Get User Info** - Requires token (will fail locally without Easy Auth)
4. **Get My Groups** - Shows your group memberships for debugging
5. **Call Test API** - Requires token + group membership

### Testing with curl

```bash
# Health check (no auth)
curl http://localhost:5000/api/health

# User info (with token)
curl -H "Authorization: Bearer <your-token>" \
     http://localhost:5000/api/userinfo

# Groups (with token)
curl -H "Authorization: Bearer <your-token>" \
     http://localhost:5000/api/groups

# Protected endpoint (with token + group membership)
curl -H "Authorization: Bearer <your-token>" \
     http://localhost:5000/api/test
```

### API Documentation

FastAPI provides automatic interactive documentation:
- **Swagger UI**: `http://localhost:5000/docs`
- **ReDoc**: `http://localhost:5000/redoc`
- **OpenAPI Schema**: `http://localhost:5000/openapi.json`

## 🔒 Security Best Practices

### Do's ✅
- Store sensitive values in `.env` files (never commit to git)
- Use HTTPS in production
- Validate tokens on every request
- Check group membership for sensitive operations
- Use OIDC for CI/CD (no static credentials)
- Cache Azure AD public keys (implemented with `@lru_cache`)
- Monitor authentication logs in Azure AD

### Don'ts ❌
- Don't trust client-side authentication alone
- Don't commit `.env` files to version control
- Don't skip token signature verification
- Don't use expired or malformed tokens
- Don't hardcode secrets in code

## 🛠️ Troubleshooting

### Token Validation Fails
- Verify `TENANT_ID` matches your Azure AD tenant
- Ensure `FRONTEND_APP_ID` matches your app registration
- Check that the token hasn't expired
- Confirm Azure AD public keys are accessible

### Authorization Fails (403 Forbidden)
- Verify user is a member of the security group in Azure AD
- Confirm `AUTHORIZED_GROUP_ID` is correct (use Azure AD Object ID)
- Ensure "groups" claim is included in ID tokens (check Azure AD token configuration)
- Use `/api/groups` endpoint to see the user's groups

### CORS Errors
- Add frontend URL to `CORS_ORIGINS` in backend `.env`
- Verify CORS middleware is configured in `main.py`
- Check that credentials are included in frontend requests

### Local Development Issues
- Easy Auth only works in Azure - local testing requires manual token handling
- Use `/api/health` to verify backend is running
- Check browser console for frontend errors
- Review backend logs for authentication errors

## 📚 Additional Documentation

- **`.github/copilot-instructions.md`** - Comprehensive project documentation
  - Detailed architecture explanation
  - Authentication vs Authorization concepts
  - Dependency injection patterns
  - Code examples for adding new endpoints
  - Troubleshooting guide

## 🎯 Next Steps

1. **Set up Azure AD**:
   - Create App Registration
   - Configure token claims (include "groups")
   - Create security group
   - Add users to group

2. **Configure Environment**:
   - Copy `.env.example` to `.env` in both frontend and backend
   - Fill in Azure AD values

3. **Test Locally**:
   - Start backend: `cd backend && python main.py`
   - Start frontend: `cd frontend && npm run dev`
   - Access `http://localhost:3000`

4. **Deploy to Azure**:
   - Set up OIDC federated credentials for GitHub Actions
   - Configure GitHub secrets
   - Run deployment workflows
   - Enable Easy Auth on both App Services

5. **Verify Deployment**:
   - Test authentication flow
   - Verify token validation
   - Test group-based authorization
   - Monitor logs for issues

## 📝 Notes

- This is a **Proof of Concept** - add additional security layers for production
- The backend uses FastAPI, not Flask
- Token validation happens server-side for security
- Group IDs are Azure AD Object IDs (GUIDs)
- Easy Auth is managed by Azure App Service at the platform level

## 🤝 Contributing

This project demonstrates authentication patterns for Azure AD. Feel free to extend it for your use case.

---

**Happy coding!** 🚀
