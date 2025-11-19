# Generate unique suffix for resource names
resource "random_string" "suffix" {
  length  = 8
  special = false
  upper   = false
}

# Common tags
locals {
  common_tags = merge(
    var.tags,
    {
      Environment = var.environment
      Project     = "Frontend-Backend-Auth-POC"
      ManagedBy   = "Terraform"
    }
  )

  resource_prefix = "${var.project_name}-${var.environment}"
  
  # Resource names
  app_service_plan_name    = "asp-${local.resource_prefix}-${random_string.suffix.result}"
  backend_app_name         = "api-${local.resource_prefix}-${random_string.suffix.result}"
  client_frontend_app_name = "client-${local.resource_prefix}-${random_string.suffix.result}"
  admin_frontend_app_name  = "admin-${local.resource_prefix}-${random_string.suffix.result}"
  
  # Computed values
  backend_url         = "https://${module.backend_app.default_hostname}"
  client_frontend_url = "https://${module.client_frontend_app.default_hostname}"
  admin_frontend_url  = "https://${module.admin_frontend_app.default_hostname}"
  
  backend_api_url = var.backend_api_url != "" ? var.backend_api_url : local.backend_url
}

# App Service Plan
module "app_service_plan" {
  source = "./modules/app_service_plan"

  name                = local.app_service_plan_name
  location            = var.location
  resource_group_name = var.resource_group_name
  os_type             = "Linux"
  sku_name            = "B1"
  tags                = local.common_tags
}

# Backend API App Service
module "backend_app" {
  source = "./modules/app_service"

  name                = local.backend_app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = module.app_service_plan.id
  runtime_stack       = "python"
  runtime_version     = "3.11"
  app_command_line    = "uvicorn main:app --host 0.0.0.0 --port 8000"

  app_settings = {
    "SCM_DO_BUILD_DURING_DEPLOYMENT"        = "true"
    "ENVIRONMENT"                           = var.environment
    "TENANT_ID"                             = var.tenant_id
    "FRONTEND_APP_ID"                       = var.app_registration_client_id
    "AUTHORIZED_GROUP_ID"                   = var.authorized_group_id
    "CORS_ORIGINS"                          = "${local.client_frontend_url},${local.admin_frontend_url}"
    "MICROSOFT_PROVIDER_AUTHENTICATION_SECRET" = var.app_registration_client_secret
  }

  tags = local.common_tags
}

# Backend Easy Auth Configuration
module "backend_easy_auth" {
  source = "./modules/easy_auth"

  app_service_id           = module.backend_app.id
  tenant_id                = var.tenant_id
  client_id                = var.app_registration_client_id
  require_authentication   = false # Public health endpoint needs no auth
  unauthenticated_action   = "Return401"
  
  allowed_audiences = [
    "api://${var.app_registration_client_id}",
    var.app_registration_client_id
  ]
}

# Client Frontend App Service
module "client_frontend_app" {
  source = "./modules/app_service"

  name                = local.client_frontend_app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = module.app_service_plan.id
  runtime_stack       = "node"
  runtime_version     = "20-lts"
  app_command_line    = "node server.js"

  app_settings = {
    "REACT_APP_API_URL"                        = local.backend_api_url
    "WEBSITE_NODE_DEFAULT_VERSION"             = "20-lts"
    "MICROSOFT_PROVIDER_AUTHENTICATION_SECRET" = var.app_registration_client_secret
  }

  tags = local.common_tags
}

# Client Frontend Easy Auth Configuration
module "client_frontend_easy_auth" {
  source = "./modules/easy_auth"

  app_service_id           = module.client_frontend_app.id
  tenant_id                = var.tenant_id
  client_id                = var.app_registration_client_id
  require_authentication   = true
  unauthenticated_action   = "RedirectToLoginPage"
  
  login_parameters = [
    "openid",
    "profile", 
    "email"
  ]
}

# Admin Frontend App Service
module "admin_frontend_app" {
  source = "./modules/app_service"

  name                = local.admin_frontend_app_name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = module.app_service_plan.id
  runtime_stack       = "node"
  runtime_version     = "20-lts"
  app_command_line    = "node server.js"

  app_settings = {
    "REACT_APP_API_URL"                        = local.backend_api_url
    "WEBSITE_NODE_DEFAULT_VERSION"             = "20-lts"
    "MICROSOFT_PROVIDER_AUTHENTICATION_SECRET" = var.app_registration_client_secret
  }

  tags = local.common_tags
}

# Admin Frontend Easy Auth Configuration
module "admin_frontend_easy_auth" {
  source = "./modules/easy_auth"

  app_service_id           = module.admin_frontend_app.id
  tenant_id                = var.tenant_id
  client_id                = var.app_registration_client_id
  require_authentication   = true
  unauthenticated_action   = "RedirectToLoginPage"
  
  login_parameters = [
    "openid",
    "profile",
    "email"
  ]
}
