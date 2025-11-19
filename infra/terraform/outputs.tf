output "app_service_plan_name" {
  description = "Name of the App Service Plan"
  value       = module.app_service_plan.name
}

output "backend_app_name" {
  description = "Name of the Backend App Service"
  value       = module.backend_app.name
}

output "backend_url" {
  description = "URL of the Backend API"
  value       = local.backend_url
}

output "client_frontend_app_name" {
  description = "Name of the Client Frontend App Service"
  value       = module.client_frontend_app.name
}

output "client_frontend_url" {
  description = "URL of the Client Frontend"
  value       = local.client_frontend_url
}

output "admin_frontend_app_name" {
  description = "Name of the Admin Frontend App Service"
  value       = module.admin_frontend_app.name
}

output "admin_frontend_url" {
  description = "URL of the Admin Frontend"
  value       = local.admin_frontend_url
}

output "redirect_uris" {
  description = "Redirect URIs to configure in Azure AD App Registration"
  value = [
    "${local.backend_url}/.auth/login/aad/callback",
    "${local.client_frontend_url}/.auth/login/aad/callback",
    "${local.admin_frontend_url}/.auth/login/aad/callback"
  ]
}
