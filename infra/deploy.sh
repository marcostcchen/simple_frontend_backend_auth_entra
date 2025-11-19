#!/bin/bash
# Deployment script for Infrastructure as Code

set -e

# Configuration
RESOURCE_GROUP="${RESOURCE_GROUP:-rg-auth-poc-dev}"
LOCATION="${LOCATION:-eastus}"
TEMPLATE_FILE="main.bicep"
PARAMETERS_FILE="main.parameters.json"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${GREEN}=== Azure Infrastructure Deployment ===${NC}"
echo ""

# Check if Azure CLI is installed
if ! command -v az &> /dev/null; then
    echo -e "${RED}Error: Azure CLI is not installed${NC}"
    echo "Install from: https://docs.microsoft.com/cli/azure/install-azure-cli"
    exit 1
fi

# Check if logged in
if ! az account show &> /dev/null; then
    echo -e "${YELLOW}Not logged in to Azure. Running 'az login'...${NC}"
    az login
fi

# Display current subscription
echo -e "${GREEN}Current Azure subscription:${NC}"
az account show --query "{Name:name, SubscriptionId:id, TenantId:tenantId}" -o table
echo ""

# Check if parameters file exists
if [ ! -f "$PARAMETERS_FILE" ]; then
    echo -e "${RED}Error: Parameters file not found: $PARAMETERS_FILE${NC}"
    echo "Copy main.parameters.example.json to main.parameters.json and fill in your values"
    exit 1
fi

# Confirm deployment
echo -e "${YELLOW}About to deploy infrastructure to:${NC}"
echo "  Resource Group: $RESOURCE_GROUP"
echo "  Location: $LOCATION"
echo ""
read -p "Continue? (y/n) " -n 1 -r
echo ""
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Deployment cancelled"
    exit 0
fi

# Create resource group if it doesn't exist
echo -e "${GREEN}Ensuring resource group exists...${NC}"
az group create \
  --name "$RESOURCE_GROUP" \
  --location "$LOCATION" \
  --output table

echo ""
echo -e "${GREEN}Deploying infrastructure...${NC}"
echo "This may take several minutes..."
echo ""

# Deploy Bicep template
az deployment group create \
  --resource-group "$RESOURCE_GROUP" \
  --template-file "$TEMPLATE_FILE" \
  --parameters "$PARAMETERS_FILE" \
  --output table

echo ""
echo -e "${GREEN}Deployment completed successfully!${NC}"
echo ""

# Show outputs
echo -e "${GREEN}Deployment outputs:${NC}"
az deployment group show \
  --resource-group "$RESOURCE_GROUP" \
  --name "main" \
  --query "properties.outputs" \
  --output json

echo ""
echo -e "${YELLOW}=== Next Steps ===${NC}"
echo "1. Update Azure AD App Registration redirect URIs with the URLs from outputs above"
echo "2. Configure client secrets in App Services:"
echo "   az webapp config appsettings set --resource-group $RESOURCE_GROUP --name <app-name> --settings MICROSOFT_PROVIDER_AUTHENTICATION_SECRET=<secret>"
echo "3. Deploy application code using GitHub Actions workflows"
echo "4. Test authentication and authorization"
echo ""
echo -e "${GREEN}Done!${NC}"
