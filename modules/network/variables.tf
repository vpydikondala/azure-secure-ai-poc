variable "name" {
  type = string
}
variable "location" {
  type = string
}
variable "resource_group" {
  type = string
}
variable "address_space" {
  type = list(string)
}
variable "subnets" { # map of name => CIDR
  type = map(string)
}
variable "tags" {
  type    = map(string)
  default = {}
}
variable "ddos_protection_plan_id" {
  type    = string
  default = null
}

