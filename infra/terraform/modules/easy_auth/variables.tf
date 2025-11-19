variable "app_service_id" {
  description = "The ID of the App Service"
  type        = string
}

variable "tenant_id" {
  description = "The Azure AD Tenant ID"
  type        = string
}

variable "client_id" {
  description = "The Azure AD App Registration Client ID"
  type        = string
}

variable "require_authentication" {
  description = "Whether to require authentication"
  type        = bool
  default     = true
}

variable "unauthenticated_action" {
  description = "Action to take when unauthenticated"
  type        = string
  default     = "RedirectToLoginPage"
}

variable "allowed_audiences" {
  description = "List of allowed audiences for token validation"
  type        = list(string)
  default     = []
}

variable "login_parameters" {
  description = "Login parameters/scopes"
  type        = list(string)
  default     = null
}

variable "excluded_paths" {
  description = "Paths to exclude from authentication"
  type        = list(string)
  default     = []
}
