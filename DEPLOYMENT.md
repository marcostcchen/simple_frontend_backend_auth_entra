# Deployment Guide

This guide provides step-by-step instructions for deploying the Frontend-Backend Authentication POC to Azure.

## Overview

The solution consists of:
- **Backend API** (Python/FastAPI) - JWT token validation and business logic
- **Client Frontend** (React/Node.js) - End-user interface
- **Admin Frontend** (React/Node.js) - Administrative interface
- **Infrastructure** (Terraform) - All Azure resources

## Prerequisites

### Azure Requirements

1. **Azure Subscription**
   - Active Azure subscription
   - Contributor or Owner access

2. **Azure AD Tenant**
   - Access to create App Registrations
   - Access to create Security Groups

3. **Azure CLI**
   ```bash
   az --version  # Should be 2.50.0 or higher
   az login
   ```

### Development Tools

1. **Git**
2. **Node.js 20 LTS**
3. **Python 3.11**
4. **Code Editor** (VS Code recommended)

## Step 1: Azure AD Configuration

### 1.1 Create App Registration

1. Go to Azure Portal → Azure Active Directory → App Registrations
2. Click "New registration"
3. Configure:
   - **Name**: `frontend-backend-auth-poc`
   - **Supported account types**: Single tenant
   - **Redirect URI**: Leave blank (will configure after deployment)
4. Click "Register"
5. **Note the Application (client) ID** - you'll need this later

### 1.2 Create Client Secret

1. In your App Registration, go to "Certificates & secrets"
2. Click "New client secret"
3. Configure:
   - **Description**: `Deployment secret`
   - **Expires**: 24 months (or your organization's policy)
4. Click "Add"
5. **Copy the secret value immediately** - you won't be able to see it again

### 1.3 Configure Token Claims

1. In your App Registration, go to "Token configuration"
2. Click "Add groups claim"
3. Select:
   - ✅ Security groups
   - ✅ Groups assigned to the application
4. Click "Add"

### 1.4 Create Security Group

1. Go to Azure Portal → Azure Active Directory → Groups
2. Click "New group"
3. Configure:
   - **Group type**: Security
   - **Group name**: `AuthorizedUsers`
   - **Group description**: `Users authorized to access protected endpoints`
4. Click "Create"
5. Add yourself to the group
6. **Note the Object ID** - you'll need this later

## Step 2: GitHub Configuration

### 2.1 Fork or Clone Repository

```bash
git clone https://github.com/marcostcchen/simple_frontend_backend_auth_entra.git
cd simple_frontend_backend_auth_entra
```

### 2.2 Configure GitHub Secrets

If using GitHub Actions, configure these secrets in your repository:

1. Go to Settings → Secrets and variables → Actions
2. Add these secrets:
   - `AZURE_CLIENT_ID`: From your OIDC federated credential
   - `AZURE_TENANT_ID`: Your Azure AD Tenant ID
   - `AZURE_SUBSCRIPTION_ID`: Your Azure Subscription ID
   - `APP_REGISTRATION_CLIENT_SECRET`: The client secret from Step 1.2

### 2.3 Set Up OIDC Federated Credentials (Recommended)

Instead of storing credentials, use OIDC for GitHub Actions:

1. In your App Registration, go to "Certificates & secrets"
2. Click "Federated credentials" → "Add credential"
3. Select "GitHub Actions deploying Azure resources"
4. Configure:
   - **Organization**: Your GitHub username/org
   - **Repository**: Repository name
   - **Entity type**: Branch
   - **GitHub branch name**: main
5. Click "Add"

## Step 3: Deploy Infrastructure

### Option A: Using GitHub Actions (Recommended)

1. Go to Actions tab in GitHub
2. Select "Deploy Infrastructure" workflow
3. Click "Run workflow"
4. Enter parameters:
   - **Resource Group**: `rg-auth-poc-dev`
   - **Location**: `eastus`
   - **Environment**: `dev`
   - **Tenant ID**: Your Azure AD Tenant ID
   - **App Registration Client ID**: From Step 1.1
   - **Authorized Group ID**: From Step 1.4
5. Click "Run workflow"
6. Wait for deployment to complete (~5 minutes)
7. **Note the outputs** - App Service names and URLs

### Option B: Using Azure CLI

1. Navigate to infrastructure directory:
   ```bash
   cd infra
   ```

2. Copy and configure parameters:
   ```bash
   cp main.parameters.example.json main.parameters.json
   # Edit main.parameters.json with your values
   ```

3. Run deployment script:
   ```bash
   ./deploy.sh
   ```

4. Follow prompts and wait for completion

## Step 4: Update App Registration Redirect URIs

After infrastructure deployment, update redirect URIs:

1. Go to your App Registration → Authentication
2. Click "Add a platform" → "Web"
3. Add these redirect URIs (replace with your actual app names):
   ```
   https://<backend-app-name>.azurewebsites.net/.auth/login/aad/callback
   https://<client-app-name>.azurewebsites.net/.auth/login/aad/callback
   https://<admin-app-name>.azurewebsites.net/.auth/login/aad/callback
   ```
4. Check:
   - ✅ ID tokens
   - ✅ Access tokens
5. Click "Configure"

## Step 5: Deploy Application Code

### 5.1 Deploy Backend

**Using GitHub Actions:**

1. Go to Actions → "Deploy Backend"
2. Click "Run workflow"
3. Enter:
   - **App Service Name**: Backend app name from infrastructure outputs
   - **Resource Group**: Same as infrastructure
   - **Environment**: dev
4. Wait for completion (~3 minutes)

**Using Azure CLI:**

```bash
cd backend
az webapp up --name <backend-app-name> --resource-group <rg-name>
```

### 5.2 Deploy Client Frontend

**Using GitHub Actions:**

1. Go to Actions → "Deploy Frontend"
2. Click "Run workflow"
3. Enter:
   - **App Service Name**: Client frontend app name
   - **Resource Group**: Same as infrastructure
   - **Environment**: dev
4. Wait for completion (~5 minutes)

### 5.3 Deploy Admin Frontend

**Using GitHub Actions:**

1. Go to Actions → "Deploy Admin Frontend"
2. Click "Run workflow"
3. Enter:
   - **App Service Name**: Admin frontend app name
   - **Resource Group**: Same as infrastructure
   - **Environment**: dev
4. Wait for completion (~5 minutes)

## Step 6: Verify Deployment

### 6.1 Check Backend API

1. Navigate to: `https://<backend-app-name>.azurewebsites.net/docs`
2. You should see the FastAPI Swagger documentation
3. Test the health endpoint: `/api/health`

### 6.2 Test Client Frontend

1. Navigate to: `https://<client-app-name>.azurewebsites.net`
2. You should be redirected to Azure AD login
3. Sign in with your Azure AD account
4. You should see the client interface
5. Test the "Check Backend Health" button
6. Test the "Get User Info" button

### 6.3 Test Admin Frontend

1. Navigate to: `https://<admin-app-name>.azurewebsites.net`
2. Sign in with your Azure AD account
3. You should see the admin interface (pink/yellow theme)
4. Verify you can access the same backend endpoints

### 6.4 Test Authorization

1. In either frontend, click "Call Test API"
2. If you're a member of the authorized group, you should see a success message
3. If not, you should see a 403 Forbidden error

## Step 7: Monitor and Troubleshoot

### View Application Logs

**Azure Portal:**
1. Go to your App Service
2. Select "Log stream" in the left menu
3. Watch for errors or authentication issues

**Azure CLI:**
```bash
az webapp log tail --name <app-name> --resource-group <rg-name>
```

### Common Issues

**Issue: Authentication not working**
- Verify redirect URIs are configured correctly
- Check that client secret is set in App Service settings
- Verify Easy Auth is enabled on the App Service

**Issue: 403 Forbidden errors**
- Verify user is member of the security group
- Check that `AUTHORIZED_GROUP_ID` is set correctly
- Ensure groups claim is included in tokens

**Issue: CORS errors**
- Verify `CORS_ORIGINS` includes both frontend URLs
- Check that URLs use HTTPS

**Issue: Backend not connecting to frontend**
- Verify `REACT_APP_API_URL` is set correctly in frontend
- Check backend is running and accessible

## Step 8: Production Considerations

### Security

1. **Rotate Secrets**: Set up automatic secret rotation
2. **Key Vault**: Use Azure Key Vault for secret storage
3. **Conditional Access**: Configure Azure AD conditional access policies
4. **Private Endpoints**: Consider using Private Link for enhanced security

### Scalability

1. **App Service Plan**: Upgrade from B1 to appropriate tier (S1, P1v2, etc.)
2. **Auto-scaling**: Enable auto-scaling based on metrics
3. **CDN**: Add Azure CDN for frontend static assets
4. **Application Gateway**: Add Azure Application Gateway with WAF

### Monitoring

1. **Application Insights**: Enable for all App Services
2. **Alerts**: Set up alerts for errors, performance, availability
3. **Log Analytics**: Centralize logs for analysis
4. **Dashboard**: Create Azure Dashboard for monitoring

### CI/CD

1. **Environments**: Set up dev, staging, and production environments
2. **Approval Gates**: Require approval for production deployments
3. **Automated Testing**: Add integration and E2E tests
4. **Rollback Plan**: Document rollback procedures

## Step 9: Clean Up (Optional)

To remove all resources:

```bash
az group delete --name rg-auth-poc-dev --yes --no-wait
```

**Warning**: This will delete all resources in the resource group permanently.

## Costs Estimation

Approximate monthly costs (East US, B1 tier):
- App Service Plan (B1): ~$13.14/month
- Total: ~$13.14/month (all 3 apps share the same plan)

For production workloads, costs will vary based on:
- App Service Plan tier
- Network bandwidth
- Additional services (Application Insights, Key Vault, etc.)

## Support

- **Documentation**: See README.md, infra/terraform/README.md, and .github/copilot-instructions.md
- **Issues**: Report issues on GitHub
- **Security**: See SECURITY.md for security reporting

## Next Steps

1. Customize the UI for your brand
2. Add more API endpoints as needed
3. Implement additional authorization rules
4. Set up monitoring and alerts
5. Plan for production deployment

---

**Congratulations!** You've successfully deployed the Frontend-Backend Authentication POC.
