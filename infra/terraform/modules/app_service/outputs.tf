output "id" {
  description = "The ID of the App Service"
  value       = azurerm_linux_web_app.this.id
}

output "name" {
  description = "The name of the App Service"
  value       = azurerm_linux_web_app.this.name
}

output "default_hostname" {
  description = "The default hostname of the App Service"
  value       = azurerm_linux_web_app.this.default_hostname
}
