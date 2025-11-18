# Frontend React Application

A React application with Azure AD authentication that communicates with the FastAPI backend using Bearer token authentication.

## Features

- **Health Check**: Tests if the backend API is running (no authentication)
- **User Info**: Displays authenticated user information from validated JWT token
- **Groups Debug**: Shows user's Azure AD group memberships for authorization testing
- **Test Endpoint**: Protected endpoint requiring both authentication and group membership
- **Token Handling**: Automatically retrieves ID token from Easy Auth `/.auth/me` endpoint
- **Bearer Authentication**: Sends tokens using standard `Authorization: Bearer <token>` header

## Local Development

### Quick Start

1. Install dependencies:
```bash
npm install
```

2. Configure environment variables:
```bash
cp .env.example .env
```

Edit `.env`:
```env
REACT_APP_API_URL=http://localhost:5000
```

3. Start the development server:
```bash
npm run dev
```

The app will be available at `http://localhost:3000`

**Note**: For production mode, use:
```bash
npm start
```
This runs the Express.js server that serves the built React files.

### Development vs Production

- **Development** (`npm run dev`): Uses `react-scripts start` with hot reload
- **Production** (`npm start`): Uses Express.js server with built static files

## Environment Variables

Create a `.env` file in the frontend folder:

```env
# Backend API URL
REACT_APP_API_URL=http://localhost:5000
```

For Azure deployment:
```env
REACT_APP_API_URL=https://your-backend-app.azurewebsites.net
```

## Building for Production

```bash
npm run build
```

This creates an optimized production build in the `build` folder with:
- Minified JavaScript bundles
- Optimized CSS
- Asset optimization
- Production-ready static files

## Deployment to Azure App Service

### Option 1: Automated Deployment with PowerShell Script

Use the provided deployment script:

```powershell
.\deploy-final.ps1
```

This script will:
1. Build the React application (`npm run build`)
2. Create a deployment package containing:
   - Built React files (`build/` folder)
   - Express.js server (`server.js`)
   - Production `package.json` with minimal dependencies
3. Install production dependencies (Express.js only)
4. Deploy to Azure App Service with Node 20 LTS runtime

**Default Configuration:**
- Resource Group: `rg-wsp-testing`
- App Name: `wsp-frontend`
- Runtime: Node.js 20 LTS

Edit the script to customize these values.

### Option 2: GitHub Actions Workflow

Use the automated deployment workflow: `.github/workflows/deploy-frontend.yml`

**To deploy:**
1. Go to "Actions" tab in GitHub
2. Select "Deploy Frontend" workflow
3. Click "Run workflow"
4. Enter your App Service name and resource group
5. Select environment (development/staging/production)
6. Click "Run workflow"

**Prerequisites:**
- Configure OIDC federated credentials in Azure
- Set GitHub secrets: `AZURE_CLIENT_ID`, `AZURE_TENANT_ID`, `AZURE_SUBSCRIPTION_ID`

### Option 3: Manual Deployment

1. Build the application:
```bash
npm run build
```

2. Create a deployment package:
```bash
mkdir deploy-package
cp -r build deploy-package/
cp server.js deploy-package/
```

3. Create `package.json` in `deploy-package/`:
```json
{
  "name": "frontend",
  "version": "1.0.0",
  "main": "server.js",
  "scripts": {
    "start": "node server.js"
  },
  "dependencies": {
    "express": "^4.18.2"
  },
  "engines": {
    "node": ">=18.0.0"
  }
}
```

4. Deploy to Azure App Service using Azure CLI or portal

### Production Server (server.js)

The Express.js server (`server.js`) provides:
- Serves static React files from `build/` folder
- Handles client-side routing (returns `index.html` for all routes)
- Configures proper MIME types
- Sets caching headers for optimal performance
- Supports Single Page Application (SPA) routing

## Azure Configuration

### App Service Settings

1. **Application Settings**:
   - Set `REACT_APP_API_URL` to your backend API URL
   - Example: `https://your-backend-app.azurewebsites.net`

2. **Startup Command**:
   - Default: `node server.js` (automatically detected from `package.json`)
   - Or explicitly set in Azure portal: Configuration → General settings → Startup Command

3. **Enable Easy Auth**:
   - Navigate to Authentication in Azure portal
   - Add identity provider (Microsoft/Azure AD)
   - Configure token store (enabled)
   - Allow unauthenticated access: No
   - Token configuration: Include groups claim in ID tokens

### CORS Configuration

If backend is on a different domain, configure CORS in the backend App Service:
- Go to backend App Service → CORS
- Add frontend URL: `https://your-frontend-app.azurewebsites.net`
- Or configure in backend code (already done in FastAPI)

## Authentication Flow

1. **User Access**: User navigates to frontend URL
2. **Easy Auth**: Azure App Service redirects to Azure AD login
3. **Login**: User authenticates with Azure AD credentials
4. **Redirect**: Easy Auth stores token and redirects back to app
5. **Token Retrieval**: Frontend calls `/.auth/me` to get ID token
6. **API Calls**: Frontend includes token in `Authorization: Bearer <token>` header
7. **Backend Validation**: Backend validates JWT signature and claims
8. **Authorization Check**: Backend verifies group membership for protected endpoints
9. **Response**: Backend returns data or 403 Forbidden

## Testing

### Local Testing

1. Start backend:
```bash
cd backend
python main.py
```

2. Start frontend:
```bash
cd frontend
npm run dev
```

3. Open `http://localhost:3000`

4. Test endpoints:
   - **Health Check**: Should work without authentication
   - **User Info**: Requires token (will fail locally without Easy Auth)
   - **Groups**: Shows group memberships for debugging authorization
   - **Test API**: Requires token + group membership

### Testing in Azure

With both frontend and backend deployed and Easy Auth enabled:

1. Visit your frontend URL: `https://your-frontend-app.azurewebsites.net`
2. Azure AD login should appear automatically
3. After login, all features should work:
   - Health Check: ✅ (public)
   - User Info: ✅ (authenticated)
   - Groups: ✅ (shows your groups)
   - Test API: ✅ (if you're in the authorized group) or ❌ (if not)

## Troubleshooting

### Token Not Available Locally
**Issue**: `/.auth/me` returns 401 or empty
**Solution**: Easy Auth only works in Azure. For local testing, you can:
- Deploy to Azure for full testing
- Use mock tokens for development
- Test backend directly with curl

### CORS Errors
**Issue**: Browser blocks API requests
**Solution**: 
- Verify backend CORS settings include frontend URL
- Check `REACT_APP_API_URL` is correct
- Ensure credentials are included in fetch requests

### Authorization Fails (403)
**Issue**: User authenticated but `/api/test` returns 403
**Solution**:
- Verify user is in the authorized Azure AD security group
- Check backend `AUTHORIZED_GROUP_ID` matches group Object ID
- Use `/api/groups` to see user's groups
- Ensure "groups" claim is included in ID token (Azure AD configuration)

### Build Errors
**Issue**: `npm run build` fails
**Solution**:
- Delete `node_modules` and `package-lock.json`
- Run `npm install` again
- Check Node.js version (should be ≥18)

### Deployment Issues
**Issue**: App doesn't start in Azure
**Solution**:
- Check App Service logs (Log stream)
- Verify startup command: `node server.js`
- Ensure `express` is installed in deployment package
- Check Application Insights for errors

## Project Structure

```
frontend/
├── src/
│   ├── App.js              # Main React component
│   ├── App.css             # Component styles
│   ├── index.js            # React entry point
│   └── index.css           # Global styles
├── public/
│   ├── index.html          # HTML template
│   └── favicon.ico         # App icon
├── build/                  # Production build output (gitignored)
├── server.js               # Express.js production server
├── package.json            # Dependencies and scripts
├── package-lock.json       # Dependency lock file
├── .env.example            # Environment variable template
├── .env                    # Local environment variables (gitignored)
├── deploy-final.ps1        # PowerShell deployment script
└── README.md               # This file
```

## Available Scripts

- `npm run dev` - Start development server with hot reload
- `npm start` - Start production Express server
- `npm run build` - Build optimized production bundle
- `npm test` - Run test suite (if configured)
- `npm run serve` - Serve production build locally with `serve` package

## Additional Resources

- Main project documentation: `../README.md`
- Backend documentation: `../backend/`
- Detailed architecture: `../.github/copilot-instructions.md`
- FastAPI backend: `../backend/main.py`
- GitHub Actions workflows: `../.github/workflows/`

## Notes

- The app uses **Bearer token authentication**, not Easy Auth headers
- Tokens are retrieved from `/.auth/me` endpoint
- Backend validates JWT tokens server-side for security
- Easy Auth is configured at Azure App Service level
- Group-based authorization uses Azure AD security groups
- This is a **Proof of Concept** - enhance security for production use

---

**For detailed project documentation, see the main README.md file.**
