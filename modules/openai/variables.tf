variable "name_prefix" {
  type = string
}
variable "location" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "ai_agent_subnet_id" {
  type = string
}
variable "pe_subnet_id" {
  type = string
}
variable "private_dns_id" {
  type = string
}
variable "model_name" {
  type = string
}
variable "model_version" {
  type = string
}
variable "deployment_name" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}
variable "depends_on_network" { type = any }
variable "depends_on_rg" { type = any }
variable "depends_on_dns" { type = any }