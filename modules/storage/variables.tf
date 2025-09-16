variable "name_prefix" {
  type = string
}
variable "location" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}
# modules/storage/variables.tf
variable "pe_subnet_id" {
  type = string
}
variable "private_dns_blob_zone_id" {
  type = string
}
variable "depends_on_network" { type = any }
variable "depends_on_rg" { type = any }
variable "depends_on_dns" { type = any }