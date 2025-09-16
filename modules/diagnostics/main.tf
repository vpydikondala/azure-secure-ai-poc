resource "azurerm_monitor_diagnostic_setting" "this" {
for_each = var.law_workspace_id == null ? {} : {
  for k in var.target_keys : k => var.targets[k]
}


  name                       = "diag-${each.key}"
  target_resource_id         = each.value
  log_analytics_workspace_id = var.law_workspace_id

  dynamic "enabled_log" {
    for_each = toset(lookup(var.log_categories_by_resource, each.key, []))
    content {
      category = enabled_log.value
    }
  }

  enabled_metric {
    category = "AllMetrics"
  }
}
