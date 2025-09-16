output "foundry_id" {
  value = azapi_resource.foundry.id
}

output "endpoint" {
  value = try(azapi_resource.foundry.output.properties.endpoint, null)
}

output "project_id" {
  value = try(azapi_resource.project[0].id, null) # handle count
}
