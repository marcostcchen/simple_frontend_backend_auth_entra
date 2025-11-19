variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "location" {
  description = "Azure region for resources"
  type        = string
  default     = "eastus"
}

variable "resource_group_name" {
  description = "Name of the resource group"
  type        = string
}

variable "tenant_id" {
  description = "Azure AD Tenant ID"
  type        = string
}

variable "app_registration_client_id" {
  description = "Azure AD App Registration Client ID"
  type        = string
}

variable "app_registration_client_secret" {
  description = "Azure AD App Registration Client Secret"
  type        = string
  sensitive   = true
}

variable "authorized_group_id" {
  description = "Authorized Group ID for backend authorization"
  type        = string
}

variable "backend_api_url" {
  description = "Backend API URL (optional, will be auto-generated if not provided)"
  type        = string
  default     = ""
}

variable "project_name" {
  description = "Project name for resource naming"
  type        = string
  default     = "auth-poc"
}

variable "tags" {
  description = "Common tags for all resources"
  type        = map(string)
  default     = {}
}
