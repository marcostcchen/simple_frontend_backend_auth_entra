variable "name" {
  description = "The name of the App Service"
  type        = string
}

variable "location" {
  description = "The Azure region where the resource will be created"
  type        = string
}

variable "resource_group_name" {
  description = "The name of the resource group"
  type        = string
}

variable "service_plan_id" {
  description = "The ID of the App Service Plan"
  type        = string
}

variable "runtime_stack" {
  description = "The runtime stack (python or node)"
  type        = string
  default     = null
}

variable "runtime_version" {
  description = "The runtime version"
  type        = string
  default     = null
}

variable "app_command_line" {
  description = "The startup command for the app"
  type        = string
  default     = null
}

variable "app_settings" {
  description = "Application settings for the App Service"
  type        = map(string)
  default     = {}
}

variable "always_on" {
  description = "Should the app be always on"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags to apply to the resource"
  type        = map(string)
  default     = {}
}
