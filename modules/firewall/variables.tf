variable "name_prefix" {
  type = string
}
variable "location" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "firewall_subnet" {
  type = string
}
variable "route_subnet_ids" {
  type = list(string)
}
variable "tags" {
  type    = map(string)
  default = {}
}
variable "depends_on_network" {
  description = "Explicit dependency on network module"
  type        = any
}
