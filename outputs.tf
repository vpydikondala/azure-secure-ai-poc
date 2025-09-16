
output "resource_group" { value = module.rg.name }
output "app_default_hostname" {
  value = try(module.appservice[0].default_hostname, null)
}
output "appgw_public_url" { value = module.app_gateway.public_url }
output "openai_endpoint" { value = try(module.openai.endpoint, null) }
output "openai_deployment_name" { value = try(module.openai.deployment_name, null) }
output "jumpbox_name" { value = module.vm_jumpbox.name }
output "bastion_name" { value = module.bastion.name }
output "cosmos_account" { value = module.cosmos.account_name }
output "search_name" { value = module.search.name }
output "storage_account" { value = module.storage.name }
output "aifoundry_endpoint" { value = module.aifoundry.endpoint }
output "aifoundry_project_id" { value = module.aifoundry.project_id }
#output "aifoundry_deployment_name" { value = module.aifoundry.deployment }

