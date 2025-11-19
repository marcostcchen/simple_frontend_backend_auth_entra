# Terraform Configuration for Frontend-Backend Authentication POC

This directory contains Terraform infrastructure code for deploying the Frontend-Backend Authentication POC to Azure.

## Directory Structure

```
terraform/
├── main.tf                    # Main infrastructure configuration
├── variables.tf               # Variable definitions
├── outputs.tf                 # Output definitions
├── providers.tf               # Provider configuration
├── modules/                   # Reusable modules
│   ├── app_service_plan/     # App Service Plan module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   ├── app_service/          # App Service module
│   │   ├── main.tf
│   │   ├── variables.tf
│   │   └── outputs.tf
│   └── easy_auth/            # Easy Auth configuration module
│       ├── main.tf
│       ├── variables.tf
│       └── outputs.tf
└── environments/             # Environment-specific configurations
    └── dev/
        └── terraform.tfvars.example

```

## Prerequisites

1. **Terraform** >= 1.5.0
   ```bash
   terraform version
   ```

2. **Azure CLI** logged in
   ```bash
   az login
   az account show
   ```

3. **Azure AD Configuration**
   - App Registration created
   - Client secret generated
   - Security group created
   - Groups claim configured in token

## Quick Start

### 1. Initialize Terraform

```bash
cd terraform
terraform init
```

### 2. Create Resource Group

```bash
az group create --name rg-auth-poc-dev --location eastus
```

### 3. Configure Variables

Create a `terraform.tfvars` file (do not commit this):

```hcl
environment                   = "dev"
location                      = "eastus"
resource_group_name           = "rg-auth-poc-dev"
tenant_id                     = "your-tenant-id"
app_registration_client_id    = "your-app-registration-client-id"
app_registration_client_secret = "your-client-secret"
authorized_group_id           = "your-security-group-id"
project_name                  = "auth-poc"
```

Or use the example file:
```bash
cp environments/dev/terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 4. Plan Deployment

```bash
terraform plan
```

### 5. Deploy Infrastructure

```bash
terraform apply
```

Review the plan and type `yes` to confirm.

### 6. Get Outputs

```bash
terraform output
```

This will display:
- App Service names
- URLs
- Redirect URIs (to configure in Azure AD)

## Modules

### App Service Plan Module

Creates an Azure App Service Plan.

**Variables:**
- `name` - Plan name
- `location` - Azure region
- `resource_group_name` - Resource group
- `os_type` - OS type (default: Linux)
- `sku_name` - SKU (default: B1)
- `tags` - Resource tags

**Outputs:**
- `id` - Plan ID
- `name` - Plan name

### App Service Module

Creates an Azure Linux Web App.

**Variables:**
- `name` - App Service name
- `location` - Azure region
- `resource_group_name` - Resource group
- `service_plan_id` - App Service Plan ID
- `runtime_stack` - Runtime (python or node)
- `runtime_version` - Version (e.g., "3.11" or "20-lts")
- `app_command_line` - Startup command
- `app_settings` - Application settings map
- `always_on` - Always on setting
- `tags` - Resource tags

**Outputs:**
- `id` - App Service ID
- `name` - App Service name
- `default_hostname` - Default hostname

### Easy Auth Module

Configures Azure AD Easy Auth for an App Service.

**Variables:**
- `app_service_id` - App Service ID
- `tenant_id` - Azure AD Tenant ID
- `client_id` - App Registration Client ID
- `require_authentication` - Require auth flag
- `unauthenticated_action` - Action for unauth requests
- `allowed_audiences` - Token validation audiences
- `login_parameters` - Login scopes
- `excluded_paths` - Paths to exclude from auth

**Outputs:**
- `id` - Auth settings ID

## Resources Created

The Terraform configuration creates:

1. **App Service Plan** (Linux, B1 SKU)
   - Shared by all three applications
   
2. **Backend API App Service** (Python 3.11)
   - FastAPI application
   - Easy Auth with optional authentication
   - CORS configured for both frontends
   
3. **Client Frontend App Service** (Node.js 20 LTS)
   - React application for end users
   - Easy Auth with required authentication
   - Redirects to login page
   
4. **Admin Frontend App Service** (Node.js 20 LTS)
   - React application for administrators
   - Easy Auth with required authentication
   - Same authentication as client frontend

## Configuration Details

### Backend Configuration

- **Runtime**: Python 3.11
- **Startup Command**: `uvicorn main:app --host 0.0.0.0 --port 8000`
- **Easy Auth**: Optional (public endpoints available)
- **App Settings**:
  - `TENANT_ID` - Azure AD Tenant
  - `FRONTEND_APP_ID` - App Registration Client ID
  - `AUTHORIZED_GROUP_ID` - Security group for authorization
  - `CORS_ORIGINS` - Both frontend URLs

### Frontend Configuration (Client & Admin)

- **Runtime**: Node.js 20 LTS
- **Startup Command**: `node server.js`
- **Easy Auth**: Required (redirect to login)
- **App Settings**:
  - `REACT_APP_API_URL` - Backend API URL

## Environment Management

### Multiple Environments

Create environment-specific directories:

```bash
mkdir -p environments/{dev,staging,prod}
```

Create tfvars files for each environment:

```bash
cp environments/dev/terraform.tfvars.example environments/staging/terraform.tfvars
cp environments/dev/terraform.tfvars.example environments/prod/terraform.tfvars
```

Deploy to specific environment:

```bash
terraform apply -var-file="environments/staging/terraform.tfvars"
```

### Remote State

For team collaboration, configure remote state:

```hcl
terraform {
  backend "azurerm" {
    resource_group_name  = "rg-terraform-state"
    storage_account_name = "tfstateauthpoc"
    container_name       = "tfstate"
    key                  = "dev.terraform.tfstate"
  }
}
```

## Post-Deployment Steps

### 1. Update Azure AD Redirect URIs

Use the `redirect_uris` output to configure your App Registration:

```bash
terraform output redirect_uris
```

Add these URIs in Azure Portal → App Registrations → Authentication.

### 2. Deploy Application Code

Use GitHub Actions workflows to deploy:
- Backend: `.github/workflows/deploy-backend.yml`
- Client Frontend: `.github/workflows/deploy-frontend.yml`
- Admin Frontend: `.github/workflows/deploy-admin-frontend.yml`

### 3. Verify Deployment

1. Backend API: `https://<backend-app-name>.azurewebsites.net/docs`
2. Client Frontend: `https://<client-app-name>.azurewebsites.net`
3. Admin Frontend: `https://<admin-app-name>.azurewebsites.net`

## Maintenance

### Update Infrastructure

```bash
# Make changes to .tf files
terraform plan
terraform apply
```

### View Current State

```bash
terraform show
```

### List Resources

```bash
terraform state list
```

### Destroy Infrastructure

```bash
terraform destroy
```

**Warning**: This will delete all resources permanently.

## Troubleshooting

### Authentication Errors

- Verify tenant ID and client ID are correct
- Check that client secret is valid
- Ensure redirect URIs are configured

### Module Not Found

```bash
terraform init -upgrade
```

### State Lock Issues

```bash
terraform force-unlock <lock-id>
```

### Resource Already Exists

```bash
terraform import azurerm_service_plan.example /subscriptions/.../resourceGroups/.../providers/Microsoft.Web/serverfarms/...
```

## Security Best Practices

1. **Never commit `terraform.tfvars`** - Add to `.gitignore`
2. **Use Azure Key Vault** for secrets in production
3. **Enable state encryption** with remote backend
4. **Use service principals** with minimum required permissions
5. **Enable Terraform state locking** to prevent concurrent modifications
6. **Review plans carefully** before applying changes

## Cost Optimization

- Start with B1 tier (~$13/month)
- Scale up to S1/P1v2 as needed
- Use auto-scaling for production
- Monitor costs in Azure Cost Management

## Additional Resources

- [Terraform Azure Provider](https://registry.terraform.io/providers/hashicorp/azurerm/latest/docs)
- [Azure App Service Documentation](https://docs.microsoft.com/azure/app-service/)
- [Terraform Best Practices](https://www.terraform.io/docs/cloud/guides/recommended-practices/index.html)

## Support

For issues or questions:
- Check main project README.md
- Review DEPLOYMENT.md
- Open GitHub issue
