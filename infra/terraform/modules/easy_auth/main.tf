resource "azurerm_linux_web_app_auth_settings_v2" "this" {
  app_service_id = var.app_service_id

  auth_enabled                            = true
  require_authentication                  = var.require_authentication
  unauthenticated_action                  = var.unauthenticated_action
  default_provider                        = "azureactivedirectory"
  excluded_paths                          = var.excluded_paths
  require_https                           = true
  runtime_version                         = "~1"
  config_file_path                        = null
  http_route_api_prefix                   = "/.auth"

  login {
    token_store_enabled = true
  }

  active_directory_v2 {
    client_id                  = var.client_id
    tenant_auth_endpoint       = "https://sts.windows.net/${var.tenant_id}/v2.0"
    client_secret_setting_name = "MICROSOFT_PROVIDER_AUTHENTICATION_SECRET"
    
    allowed_audiences          = var.allowed_audiences
    
    dynamic "login_parameters" {
      for_each = var.login_parameters != null ? [1] : []
      content {
        login_scopes = var.login_parameters
      }
    }
  }
}
