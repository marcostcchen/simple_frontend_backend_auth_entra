# Infrastructure as Code (IaC)

This directory contains Azure Bicep templates for deploying all the infrastructure needed for the Frontend-Backend Authentication POC.

## Resources Created

The `main.bicep` template creates:

1. **App Service Plan** (Linux, Basic B1 tier)
   - Shared by all three app services
   - Can be scaled up/down as needed

2. **Backend API App Service** (Python 3.11)
   - FastAPI backend with JWT token validation
   - Easy Auth configured for optional authentication
   - CORS configured for both frontend apps

3. **Client Frontend App Service** (Node.js 20 LTS)
   - React application for client-facing interface
   - Easy Auth configured with automatic redirect
   - Connects to backend API

4. **Admin Frontend App Service** (Node.js 20 LTS)
   - React application for administrative interface
   - Easy Auth configured with automatic redirect
   - Uses same authentication as client frontend
   - Distinct UI and separate deployment

## Prerequisites

1. **Azure CLI** installed and logged in
   ```bash
   az login
   ```

2. **Azure AD App Registration**
   - Create an App Registration in Azure AD
   - Note the Client ID (Application ID)
   - Create a Client Secret
   - Configure redirect URIs (will be updated after deployment)
   - Enable ID token with "groups" claim

3. **Azure AD Security Group**
   - Create a security group for authorization
   - Note the Object ID (Group ID)
   - Add authorized users to the group

4. **Azure Subscription**
   - Ensure you have Contributor access to the subscription
   - Note your Subscription ID and Tenant ID

## Deployment Steps

### Step 1: Create Resource Group

```bash
az group create \
  --name rg-auth-poc-dev \
  --location eastus
```

### Step 2: Configure Parameters

Choose one of these options:

**Option A: Simple parameters (for testing)**

1. Copy the example parameters file:
   ```bash
   cp main.parameters.example.json main.parameters.json
   ```

2. Edit `main.parameters.json` and fill in your values:
   - `tenantId`: Your Azure AD Tenant ID
   - `appRegistrationClientId`: Your App Registration Client ID
   - `appRegistrationClientSecret`: Your App Registration Client Secret
   - `authorizedGroupId`: Your security group Object ID
   - `environment`: Environment name (dev, staging, prod)
   - `location`: Azure region (default: eastus)

**Important**: This file is git-ignored to avoid committing secrets!

**Option B: Key Vault parameters (for production)**

1. Copy the Key Vault template:
   ```bash
   cp main.parameters.keyvault.json main.parameters.json
   ```

2. Update the Key Vault reference with your values
3. Store the client secret in Azure Key Vault

### Step 3: Deploy Infrastructure

```bash
az deployment group create \
  --resource-group rg-auth-poc-dev \
  --template-file main.bicep \
  --parameters main.parameters.json
```

Or use the provided script:

```bash
./deploy.sh
```

### Step 4: Get Deployment Outputs

```bash
az deployment group show \
  --resource-group rg-auth-poc-dev \
  --name main \
  --query properties.outputs
```

The outputs will include:
- Backend API URL
- Client Frontend URL
- Admin Frontend URL
- App Service names

### Step 5: Update App Registration Redirect URIs

After deployment, update your Azure AD App Registration:

1. Go to Azure Portal → App Registrations
2. Select your app registration
3. Go to Authentication
4. Add these Redirect URIs:
   - `https://<clientFrontendAppName>.azurewebsites.net/.auth/login/aad/callback`
   - `https://<adminFrontendAppName>.azurewebsites.net/.auth/login/aad/callback`
   - `https://<backendAppName>.azurewebsites.net/.auth/login/aad/callback`

### Step 6: Configure Client Secrets in App Services

The client secret needs to be added as an application setting:

```bash
# For backend
az webapp config appsettings set \
  --resource-group rg-auth-poc-dev \
  --name <backendAppName> \
  --settings MICROSOFT_PROVIDER_AUTHENTICATION_SECRET="<your-client-secret>"

# For client frontend
az webapp config appsettings set \
  --resource-group rg-auth-poc-dev \
  --name <clientFrontendAppName> \
  --settings MICROSOFT_PROVIDER_AUTHENTICATION_SECRET="<your-client-secret>"

# For admin frontend
az webapp config appsettings set \
  --resource-group rg-auth-poc-dev \
  --name <adminFrontendAppName> \
  --settings MICROSOFT_PROVIDER_AUTHENTICATION_SECRET="<your-client-secret>"
```

### Step 7: Deploy Application Code

Use the GitHub Actions workflows to deploy the application code:

1. Deploy Backend: `.github/workflows/deploy-backend.yml`
2. Deploy Client Frontend: `.github/workflows/deploy-frontend.yml`
3. Deploy Admin Frontend: `.github/workflows/deploy-admin-frontend.yml`

Or deploy manually using Azure CLI or the provided deployment scripts.

## Parameters Reference

| Parameter | Type | Description | Required |
|-----------|------|-------------|----------|
| `environment` | string | Environment name (dev, staging, prod) | Yes |
| `location` | string | Azure region for resources | Yes |
| `tenantId` | string | Azure AD Tenant ID | Yes |
| `appRegistrationClientId` | string | App Registration Client ID | Yes |
| `appRegistrationClientSecret` | securestring | App Registration Client Secret | Yes |
| `authorizedGroupId` | string | Security group Object ID | Yes |
| `backendApiUrl` | string | Backend API URL (optional, auto-detected) | No |
| `uniqueSuffix` | string | Unique suffix for resource names (auto-generated) | No |

## Outputs Reference

| Output | Description |
|--------|-------------|
| `backendAppName` | Name of the backend App Service |
| `backendUrl` | URL of the backend API |
| `clientFrontendAppName` | Name of the client frontend App Service |
| `clientFrontendUrl` | URL of the client frontend |
| `adminFrontendAppName` | Name of the admin frontend App Service |
| `adminFrontendUrl` | URL of the admin frontend |
| `appServicePlanName` | Name of the App Service Plan |

## Resource Naming Convention

Resources are named using the following pattern:
- App Service Plan: `asp-auth-poc-{environment}-{uniqueSuffix}`
- Backend API: `api-auth-poc-{environment}-{uniqueSuffix}`
- Client Frontend: `client-auth-poc-{environment}-{uniqueSuffix}`
- Admin Frontend: `admin-auth-poc-{environment}-{uniqueSuffix}`

The `uniqueSuffix` is generated using `uniqueString(resourceGroup().id)` to ensure globally unique names.

## Easy Auth Configuration

Both frontend applications are configured with Easy Auth:
- **Require Authentication**: Yes
- **Unauthenticated Action**: Redirect to Azure AD login
- **Identity Provider**: Azure Active Directory
- **Token Store**: Enabled

The backend API has Easy Auth configured but doesn't require authentication for all endpoints (e.g., `/api/health` is public).

## Security Considerations

1. **Secrets Management**
   - Use Azure Key Vault for storing client secrets in production
   - Never commit `main.parameters.json` to version control
   - Rotate client secrets regularly

2. **Network Security**
   - All App Services enforce HTTPS only
   - FTPS is disabled
   - TLS 1.2 is the minimum version

3. **Authentication**
   - Easy Auth handles authentication at the platform level
   - Both frontends use the same App Registration
   - Backend validates JWT tokens

4. **Authorization**
   - Group-based authorization using Azure AD security groups
   - Configure different groups for different access levels if needed

## Updating Infrastructure

To update the infrastructure:

1. Modify `main.bicep`
2. Run the deployment command again
3. Azure will perform an incremental update

```bash
az deployment group create \
  --resource-group rg-auth-poc-dev \
  --template-file main.bicep \
  --parameters main.parameters.json \
  --mode Incremental
```

## Deleting Infrastructure

To delete all resources:

```bash
az group delete --name rg-auth-poc-dev --yes --no-wait
```

## Cost Estimation

Approximate monthly costs (East US region):
- App Service Plan (B1): ~$13.14/month
- Total: ~$13.14/month (all three apps share the same plan)

Costs may vary based on:
- Region
- Actual usage
- App Service Plan tier
- Additional services (e.g., Application Insights, Key Vault)

## Troubleshooting

### Deployment fails with authentication error
- Verify you're logged in: `az login`
- Check subscription: `az account show`
- Verify permissions: you need Contributor access

### Easy Auth not working
- Verify redirect URIs are configured in App Registration
- Check that client secret is set in App Service settings
- Ensure tenant ID and client ID are correct

### App won't start
- Check Application Logs in Azure Portal
- Verify startup command is correct
- Check that runtime version matches deployed code

### CORS errors
- Verify CORS_ORIGINS in backend includes both frontend URLs
- Check that URLs use HTTPS

## Additional Resources

- [Azure Bicep Documentation](https://docs.microsoft.com/azure/azure-resource-manager/bicep/)
- [Azure App Service Documentation](https://docs.microsoft.com/azure/app-service/)
- [Azure AD Authentication](https://docs.microsoft.com/azure/app-service/configure-authentication-provider-aad)
- [Easy Auth Overview](https://docs.microsoft.com/azure/app-service/overview-authentication-authorization)
