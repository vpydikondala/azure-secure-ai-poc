variable "name_prefix" {
  type = string
}
variable "location" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "subnet_id" {
  type = string
}
variable "ssh_public_key" {
  type = string
}
variable "instances" {
  type    = number
  default = 1
}
variable "tags" {
  type    = map(string)
  default = {}
}