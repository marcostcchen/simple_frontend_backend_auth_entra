#!/bin/bash
# Terraform deployment script for Infrastructure as Code

set -e

# Configuration
ENVIRONMENT="${ENVIRONMENT:-dev}"
TFVARS_FILE="${TFVARS_FILE:-terraform.tfvars}"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Terraform Infrastructure Deployment ===${NC}"
echo ""

# Check if Terraform is installed
if ! command -v terraform &> /dev/null; then
    echo -e "${RED}Error: Terraform is not installed${NC}"
    echo "Install from: https://www.terraform.io/downloads"
    exit 1
fi

echo "Terraform version:"
terraform version
echo ""

# Check if Azure CLI is installed and logged in
if ! command -v az &> /dev/null; then
    echo -e "${RED}Error: Azure CLI is not installed${NC}"
    echo "Install from: https://docs.microsoft.com/cli/azure/install-azure-cli"
    exit 1
fi

if ! az account show &> /dev/null; then
    echo -e "${YELLOW}Not logged in to Azure. Running 'az login'...${NC}"
    az login
fi

# Display current subscription
echo -e "${GREEN}Current Azure subscription:${NC}"
az account show --query "{Name:name, SubscriptionId:id, TenantId:tenantId}" -o table
echo ""

# Check if tfvars file exists
if [ ! -f "$TFVARS_FILE" ]; then
    echo -e "${RED}Error: Variables file not found: $TFVARS_FILE${NC}"
    echo "Copy and configure the example file:"
    echo "  cp environments/dev/terraform.tfvars.example terraform.tfvars"
    echo "  # Edit terraform.tfvars with your values"
    exit 1
fi

# Confirm deployment
echo -e "${YELLOW}About to deploy infrastructure:${NC}"
echo "  Environment: $ENVIRONMENT"
echo "  Variables file: $TFVARS_FILE"
echo ""
read -p "Continue? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Deployment cancelled"
    exit 0
fi

# Initialize Terraform
echo -e "${GREEN}Initializing Terraform...${NC}"
terraform init -upgrade

# Validate configuration
echo ""
echo -e "${GREEN}Validating Terraform configuration...${NC}"
terraform validate

# Format check
echo ""
echo -e "${GREEN}Checking Terraform formatting...${NC}"
terraform fmt -check -recursive || {
    echo -e "${YELLOW}Warning: Some files need formatting. Run 'terraform fmt -recursive' to fix.${NC}"
}

# Plan
echo ""
echo -e "${GREEN}Creating Terraform plan...${NC}"
terraform plan -var-file="$TFVARS_FILE" -out=tfplan

# Confirm apply
echo ""
read -p "Apply this plan? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Apply cancelled"
    rm -f tfplan
    exit 0
fi

# Apply
echo ""
echo -e "${GREEN}Applying Terraform configuration...${NC}"
terraform apply tfplan

# Clean up plan file
rm -f tfplan

echo ""
echo -e "${GREEN}Deployment completed successfully!${NC}"
echo ""

# Show outputs
echo -e "${GREEN}Deployment outputs:${NC}"
terraform output

echo ""
echo -e "${YELLOW}=== Next Steps ===${NC}"
echo "1. Configure redirect URIs in Azure AD App Registration:"
echo "   terraform output redirect_uris"
echo ""
echo "2. Deploy application code using GitHub Actions workflows:"
echo "   - Deploy Backend: .github/workflows/deploy-backend.yml"
echo "   - Deploy Client Frontend: .github/workflows/deploy-frontend.yml"
echo "   - Deploy Admin Frontend: .github/workflows/deploy-admin-frontend.yml"
echo ""
echo "3. Verify deployment by accessing the application URLs"
echo ""
echo -e "${GREEN}Done!${NC}"
