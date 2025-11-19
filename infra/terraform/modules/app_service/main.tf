resource "azurerm_linux_web_app" "this" {
  name                = var.name
  location            = var.location
  resource_group_name = var.resource_group_name
  service_plan_id     = var.service_plan_id

  https_only = true

  site_config {
    always_on        = var.always_on
    ftps_state       = "Disabled"
    minimum_tls_version = "1.2"

    dynamic "application_stack" {
      for_each = var.runtime_stack != null ? [1] : []
      content {
        python_version = var.runtime_stack == "python" ? var.runtime_version : null
        node_version   = var.runtime_stack == "node" ? var.runtime_version : null
      }
    }

    app_command_line = var.app_command_line
  }

  app_settings = var.app_settings

  tags = var.tags
}
