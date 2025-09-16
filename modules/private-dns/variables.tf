variable "resource_group" {
  type = string
}
variable "vnet_id" {
  type = string
}
variable "tags" {
  type    = map(string)
  default = {}
}