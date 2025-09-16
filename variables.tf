
variable "project" {
  type = string
}
variable "env" {
  type = string
}
variable "subscription_id" {
  type = string
}
variable "backend_fqdn" {
  description = "FQDN of the backend (usually the App Service Private Endpoint DNS)"
  type        = string
}

variable "location" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}

variable "openai" {
  type = object({
    location        = optional(string, "")
    model_name      = optional(string, "gpt-4o-mini")
    model_version   = optional(string, "2024-07-18")
    deployment_name = optional(string, "gpt4o-mini")
  })
  default = {}
}

variable "ssh_public_key" {
  type = string
}
variable "enable_webapp" {
  type    = bool
  default = false
}
variable "backend_fqdn_override" {
  type    = string
  default = null
  # e.g., "example.org" or an internal FQDN; leave null to use appservice when present
}
