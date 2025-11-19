# Admin Frontend

This is the administrative interface for the backend API. It uses the same authentication mechanism as the client-facing frontend but with a distinct UI to differentiate administrative functions.

## Features

- **Same Authentication**: Uses Azure AD authentication via Easy Auth, same as the client frontend
- **Admin UI**: Distinct visual design with admin-focused color scheme
- **Backend Integration**: Calls the same backend API endpoints with proper authorization
- **Group-Based Access**: Can be configured to require specific admin group membership

## Local Development

1. Install dependencies:
```bash
npm install
```

2. Create `.env` file:
```bash
cp .env.example .env
```

3. Configure the backend API URL in `.env`:
```env
REACT_APP_API_URL=http://localhost:5000
```

4. Start the development server:
```bash
npm run dev
```

The admin portal will run on `http://localhost:3000`

## Building for Production

```bash
npm run build
```

This creates an optimized production build in the `build` directory.

## Deployment

The admin frontend can be deployed to Azure App Service using the GitHub Actions workflow. It will be deployed as a separate App Service from the client frontend.

## Configuration

### Environment Variables

- `REACT_APP_API_URL`: Backend API URL (default: `http://localhost:5000`)

### Azure AD Setup

The admin frontend can use the same App Registration as the client frontend, or you can create a separate one if you need different permissions or group requirements.

## Differences from Client Frontend

- **Visual Design**: Different color scheme (pink/yellow gradient vs purple gradient)
- **Purpose**: Administrative functions and monitoring vs client-facing features
- **Deployment**: Separate Azure App Service for isolation
- **Authorization**: Can be configured to require admin-specific group membership

## Easy Auth Configuration

When deploying to Azure:

1. Enable Authentication on the App Service
2. Configure Azure AD as the identity provider
3. Use the same App Registration as the client frontend (or create a new one)
4. Ensure the "groups" claim is included in tokens
5. Configure group-based authorization in the backend if needed
