
variable "name_prefix" { type = string }
variable "location" { type = string }
variable "resource_group" { type = string }
variable "appsvc_subnet_id" { type = string }
variable "pe_subnet_id" { type = string }
variable "private_dns_web" { type = string }
variable "kv_id" { type = string }
variable "tags" {
  type    = map(string)
  default = {}
}
