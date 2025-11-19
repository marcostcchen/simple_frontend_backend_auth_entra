# Terraform vs Bicep Comparison

This project now supports both Terraform and Azure Bicep for infrastructure deployment.

## Quick Comparison

| Feature | Terraform | Bicep |
|---------|-----------|-------|
| **Location** | `infra/terraform/` | `infra/` |
| **Modules** | 3 modules (app_service_plan, app_service, easy_auth) | Single template |
| **State Management** | Terraform state file | Azure deployment |
| **Multi-cloud** | Yes (AWS, GCP, Azure) | Azure only |
| **Learning Curve** | Moderate | Easy (for Azure users) |
| **Community** | Large | Growing |

## When to Use Each

### Use Terraform If:
- You need multi-cloud support
- You prefer modular, reusable infrastructure code
- You want mature tooling and extensive provider ecosystem
- Your team has Terraform experience
- You need to manage non-Azure resources (e.g., GitHub, Datadog)

### Use Bicep If:
- You're Azure-only
- You want native Azure Resource Manager integration
- You prefer simpler syntax for Azure resources
- You want built-in validation with Azure
- You're new to Infrastructure as Code

## Resources Created (Both)

Both Terraform and Bicep create identical infrastructure:

1. **App Service Plan** (Linux, B1 tier)
2. **Backend App Service** (Python 3.11, FastAPI)
3. **Client Frontend App Service** (Node.js 20 LTS)
4. **Admin Frontend App Service** (Node.js 20 LTS)
5. **Easy Auth Configuration** on all three App Services

## Terraform Structure

```
infra/terraform/
├── main.tf                    # Main configuration
├── variables.tf               # Input variables
├── outputs.tf                 # Output values
├── providers.tf               # Provider configuration
├── modules/                   # Reusable modules
│   ├── app_service_plan/     # App Service Plan module
│   ├── app_service/          # App Service module
│   └── easy_auth/            # Easy Auth module
└── environments/             # Environment-specific configs
    └── dev/
        └── terraform.tfvars.example
```

## Bicep Structure

```
infra/
├── main.bicep                 # Single template
├── main.parameters.example.json
└── main.parameters.keyvault.json
```

## Deployment Commands

### Terraform
```bash
cd infra/terraform
terraform init
terraform plan
terraform apply
```

Or use the script:
```bash
cd infra/terraform
./deploy.sh
```

### Bicep
```bash
cd infra
az deployment group create \
  --resource-group rg-auth-poc-dev \
  --template-file main.bicep \
  --parameters main.parameters.json
```

Or use the script:
```bash
cd infra
./deploy.sh
```

## GitHub Actions Workflows

Both have dedicated workflows:

- **Terraform**: `.github/workflows/deploy-infrastructure-terraform.yml`
- **Bicep**: `.github/workflows/deploy-infrastructure.yml`

## Migration

If you've deployed with Bicep and want to switch to Terraform:

1. Deploy new infrastructure with Terraform (with different names)
2. Update DNS/configuration to point to new resources
3. Verify functionality
4. Destroy old Bicep resources

Or import existing resources:
```bash
terraform import azurerm_service_plan.example /subscriptions/.../resourceGroups/.../providers/Microsoft.Web/serverfarms/...
```

## Recommendation

- **New Projects**: Use Terraform for flexibility and modularity
- **Azure-Only Projects**: Either works well
- **Existing Bicep**: No need to migrate unless you need Terraform features
- **Team Preference**: Choose what your team knows best

Both options are fully supported and production-ready.
