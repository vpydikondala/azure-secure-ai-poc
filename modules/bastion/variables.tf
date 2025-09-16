variable "name_prefix" {
  type = string
}
variable "location" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "bastion_subnet_id" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}