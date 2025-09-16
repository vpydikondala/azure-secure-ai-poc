variable "law_workspace_id" { type = string }

variable "targets" {
  description = "Map of diagnostic targets by key => resource id"
  type        = map(string)
}

variable "target_keys" {
  description = "Static list of keys to enable diagnostics for"
  type        = list(string)
}
variable "log_categories_by_resource" {
  type    = map(list(string))
  default = {}
}


