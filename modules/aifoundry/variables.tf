variable "resource_group_id" { type = string }
variable "name_prefix" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "pe_subnet_id" { type = string }   # private endpoints subnet
variable "private_dns_id" { type = string } # privatelink.openai.azure.com (Foundry uses the same privatelink domain family)
variable "tags" {
  type    = map(string)
  default = {}
}
variable "create_project" {
  type    = bool
  default = false
}

# BYO stores (the ones your diagram already deploys)
variable "cosmos_account_id" { type = string }
variable "search_service_id" { type = string }
variable "storage_account_id" { type = string }

# Model deployment for Foundry (serverless)
variable "model_name" {
  type    = string
  default = "gpt-4o-mini"
}
variable "model_version" {
  type    = string
  default = "2024-07-18"
}
variable "deployment_name" {
  type    = string
  default = "gpt4o-mini"
}


variable "depends_on_cosmos" { type = any }
variable "depends_on_search" { type = any }
variable "depends_on_storage" { type = any }
