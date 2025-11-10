# Frontend React Application

A simple React application that calls the Python backend API and displays user information from Azure App Service Easy Auth.

## Local Development

1. Install dependencies:
```powershell
npm install
```

2. Start the development server:
```powershell
npm start
```

The app will be available at `http://localhost:3000`

## Features

- **Health Check**: Tests if the backend is running
- **Test Endpoint**: Simple API call to verify connectivity
- **User Info**: Displays authenticated user information when Easy Auth is enabled

## Environment Variables

Create a `.env` file in the frontend folder to configure the backend URL:

```
REACT_APP_API_URL=http://localhost:5000
```

For production (Azure deployment), set:
```
REACT_APP_API_URL=https://your-backend-app.azurewebsites.net
```

## Building for Production

```powershell
npm run build
```

This creates an optimized production build in the `build` folder.

## Deployment to Azure App Service

### Automated Deployment

Use the provided deployment script:

```powershell
.\deploy-final.ps1
```

This script will:
1. Build the React application (`npm run build`)
2. Create a deployment package with:
   - Built React files (`build` folder)
   - Express.js server (`server.js`)
   - Production dependencies
3. Deploy to Azure App Service with Node 20 LTS runtime

### Configuration

Default settings (edit in script if needed):
- **Resource Group**: `rg-wsp-testing`
- **App Name**: `wsp-frontend`
- **Runtime**: Node.js 20 LTS

### Production Server

The app uses an Express.js server (`server.js`) that:
- Serves the built React files
- Handles routing for single-page application
- Configures proper MIME types and caching
3. Configure the backend API URL in the Static Web App settings

### Option 2: Azure App Service
1. Build the app: `npm run build`
2. Deploy the `build` folder to an Azure App Service
3. Set the `REACT_APP_API_URL` environment variable in App Service configuration

## Easy Auth Testing

When both frontend and backend are deployed to Azure with Easy Auth enabled:
1. Enable Authentication on both App Services
2. Configure the same identity provider (Azure AD recommended)
3. The backend will automatically receive user info in headers
4. The frontend will display the authenticated user's information
