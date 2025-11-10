# Simple React + Python API with Azure Easy Auth Support

This project demonstrates a simple full-stack application with:
- **Frontend**: React application with Express.js server (`frontend` folder)
- **Backend**: Python Flask API (`backend` folder)
- **Azure Deployment**: Ready-to-deploy scripts for Azure App Service

## 🚀 Quick Start

### Local Development

#### Backend (Python API)

1. Navigate to the backend folder:
```powershell
cd backend
```

2. Install dependencies:
```powershell
pip install -r requirements.txt
```

3. Run the API:
```powershell
python app.py
```

Backend will run on `http://localhost:5000`

#### Frontend (React)

1. Navigate to the frontend folder:
```powershell
cd frontend
```

2. Install dependencies:
```powershell
npm install
```

3. Start the development server:
```powershell
npm start
```

Frontend will run on `http://localhost:3000`

### 🌐 Azure Deployment

#### Deploy Frontend to Azure App Service

```powershell
cd frontend
.\deploy-final.ps1
```

This script will:
1. Build the React application
2. Prepare deployment package with Express.js server
3. Install production dependencies
4. Deploy to Azure App Service (Node 20 LTS)

**Default Configuration:**
- Resource Group: `rg-wsp-testing`
- App Name: `wsp-frontend`
- Runtime: Node 20 LTS

#### Deploy Backend to Azure App Service

```powershell
cd backend
.\deploy.ps1
```

**Default Configuration:**
- Resource Group: `rg-wsp-testing`
- App Name: `wsp-backend`
- Runtime: Python 3.11

## 📋 API Endpoints

- `GET /api/health` - Health check endpoint
- `GET /api/test` - Simple test endpoint
- `GET /api/userinfo` - Get user info (Easy Auth headers when deployed)

## 🔐 Azure Easy Auth Integration

When deployed to Azure App Services with Easy Auth enabled, the backend automatically receives user authentication information through these headers:

- `X-MS-CLIENT-PRINCIPAL-NAME` - User's email/name
- `X-MS-CLIENT-PRINCIPAL-ID` - User's unique identifier
- `X-MS-CLIENT-PRINCIPAL-IDP` - Identity provider (e.g., AAD, Google)

### Testing Easy Auth Locally

When running locally without Easy Auth, the `/api/userinfo` endpoint returns demo data. Once deployed to Azure with Easy Auth enabled, it will return real authenticated user information.

## ☁️ Deployment to Azure

### Deploy Backend

1. Create a Python App Service in Azure Portal
2. Deploy the `backend` folder to the App Service
3. Enable "Authentication" in the App Service settings
4. Configure your identity provider (Azure AD recommended)

### Deploy Frontend

**Option 1: Azure Static Web Apps** (Recommended)
1. Build the frontend: `npm run build`
2. Create an Azure Static Web App
3. Deploy the `build` folder
4. Set the backend API URL in configuration

**Option 2: Azure App Service**
1. Create a Node.js App Service
2. Deploy the `frontend` folder
3. Set `REACT_APP_API_URL` environment variable to your backend URL

### Configure CORS

Make sure to configure CORS on your backend App Service to allow requests from your frontend domain.

## 🧪 Testing the Connection

Once both apps are running locally:

1. Open `http://localhost:3000` in your browser
2. Click "Check Backend Health" - should show "healthy"
3. Click "Call Test API" - should show a test message
4. Click "Get User Info" - shows demo data locally, real user data when deployed with Easy Auth

## 📁 Project Structure

```
Sample Back End Front End App/
├── backend/
│   ├── app.py              # Flask API with Easy Auth support
│   ├── requirements.txt    # Python dependencies
│   └── README.md           # Backend documentation
├── frontend/
│   ├── public/
│   │   └── index.html
│   ├── src/
│   │   ├── App.js          # Main React component
│   │   ├── App.css         # Styles
│   │   ├── index.js        # Entry point
│   │   └── index.css       # Global styles
│   ├── package.json        # Node dependencies
│   ├── .env.example        # Environment variables example
│   └── README.md           # Frontend documentation
└── README.md               # This file
```

## 💡 Key Features

- ✅ Simple and clean code structure
- ✅ CORS configured for local development
- ✅ Easy Auth header support built-in
- ✅ Responsive UI with loading states
- ✅ Error handling
- ✅ Environment-based configuration
- ✅ Ready for Azure deployment

## 🔧 Environment Variables

### Frontend (.env)
```
REACT_APP_API_URL=http://localhost:5000
```

For production:
```
REACT_APP_API_URL=https://your-backend.azurewebsites.net
```

## 📝 Notes

- The backend uses Flask-CORS to allow cross-origin requests during development
- In production, configure proper CORS settings in Azure App Service
- Easy Auth is automatically handled by Azure App Service - no code changes needed
- User authentication data is injected into request headers by Azure

## 🎯 Next Steps

1. Test locally to ensure everything works
2. Deploy backend to Azure App Service
3. Enable Easy Auth on backend App Service
4. Deploy frontend to Azure Static Web Apps or App Service
5. Configure frontend to point to backend URL
6. Test the deployed application with authentication

Enjoy building! 🚀
