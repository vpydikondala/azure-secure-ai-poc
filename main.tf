
locals {
  name_prefix = "${var.project}-${var.env}"
  vnet_cidr   = "10.100.0.0/16"
  subnets = {
    appgw        = "10.100.0.0/24"
    appsvc_int   = "10.100.1.0/24"
    private_ep   = "10.100.2.0/24"
    ai_agent_int = "10.100.3.0/24"
    firewall     = "10.100.4.0/26"
    bastion      = "10.100.5.0/26"
    build_agents = "10.100.6.0/24"
    jumpbox      = "10.100.7.0/24"
  }
  tags = merge({ project = var.project, env = var.env }, var.tags)
}
locals {
  # always-static keys; add "webapp" only when enabled (var.enable_webapp is known at plan)
  diag_target_keys = concat(
    ["appgw", "firewall", "keyvault", "storage", "cosmos", "search"],
    var.enable_webapp ? ["webapp"] : []
  )
}

locals {
  diag_targets_base = {
    appgw    = module.app_gateway.id
    firewall = module.firewall.id
    keyvault = module.keyvault.id
    storage  = module.storage.id
    cosmos   = module.cosmos.id
    search   = module.search.id
    webapp   = try(module.appservice[0].id, null) # <-- index & guard
  }

  # keep only non-null targets
  diag_targets = { for k, v in local.diag_targets_base : k => v if v != null }
}

module "rg" {
  source   = "./modules/resource-group"
  name     = "${local.name_prefix}-rg"
  location = var.location
  tags     = local.tags
}

module "ddos" {
  source         = "./modules/ddos"
  name_prefix    = local.name_prefix
  location       = var.location
  resource_group = module.rg.name
  vnet_id        = module.network.vnet_id
  # ddos attaches AFTER vnet exists; implicit dependency via vnet_id
}

module "network" {
  source                  = "./modules/network"
  name                    = "${local.name_prefix}-vnet"
  location                = var.location
  resource_group          = module.rg.name
  address_space           = [local.vnet_cidr]
  subnets                 = local.subnets
  ddos_protection_plan_id = module.ddos.id
  tags                    = local.tags
}

module "private_dns" {
  source         = "./modules/private-dns"
  resource_group = module.rg.name
  vnet_id        = module.network.vnet_id
  tags           = local.tags
}

module "keyvault" {
  source         = "./modules/keyvault"
  name_prefix    = local.name_prefix
  location       = var.location
  resource_group = module.rg.name
  tags           = local.tags
}

module "storage" {
  source                   = "./modules/storage"
  name_prefix              = local.name_prefix
  location                 = var.location
  resource_group           = module.rg.name
  pe_subnet_id             = module.network.subnet_ids["private_ep"]
  private_dns_blob_zone_id = module.private_dns.zone_ids.blob
  tags                     = local.tags
  depends_on_network       = module.network
  depends_on_rg            = module.rg
  depends_on_dns           = module.private_dns
}

module "appservice" {
  count            = var.enable_webapp ? 1 : 0
  source           = "./modules/appservice"
  name_prefix      = local.name_prefix
  location         = var.location
  resource_group   = module.rg.name
  appsvc_subnet_id = module.network.subnet_ids["appsvc_int"]
  pe_subnet_id     = module.network.subnet_ids["private_ep"]
  private_dns_web  = module.private_dns.zone_ids.web
  kv_id            = module.keyvault.id
  tags             = local.tags
}

module "diagnostics" {
  source = "./modules/diagnostics"

  law_workspace_id = try(module.appservice[0].law_workspace_id, null)

  # values may be unknown until apply — that's fine
  targets = {
    appgw    = module.app_gateway.id
    firewall = module.firewall.id
    keyvault = module.keyvault.id
    storage  = module.storage.id
    cosmos   = module.cosmos.id
    search   = module.search.id
    # only read this when enable_webapp is true because of target_keys below
    webapp = try(module.appservice[0].id, null)
  }

  # keys are KNOWN at plan time
  target_keys = local.diag_target_keys
}


module "cosmos" {
  source             = "./modules/cosmos"
  name_prefix        = local.name_prefix
  location           = var.location
  resource_group     = module.rg.name
  pe_subnet_id       = module.network.subnet_ids["private_ep"]
  private_dns_id     = module.private_dns.zone_ids.cosmos
  tags               = local.tags
  depends_on_network = module.network
  depends_on_rg      = module.rg
  depends_on_dns     = module.private_dns
}

module "search" {
  source             = "./modules/search"
  name_prefix        = local.name_prefix
  location           = var.location
  resource_group     = module.rg.name
  pe_subnet_id       = module.network.subnet_ids["private_ep"]
  private_dns_id     = module.private_dns.zone_ids.search
  tags               = local.tags
  depends_on_network = module.network
  depends_on_rg      = module.rg
  depends_on_dns     = module.private_dns
}

module "firewall" {
  source          = "./modules/firewall"
  name_prefix     = local.name_prefix
  location        = var.location
  resource_group  = module.rg.name
  firewall_subnet = module.network.subnet_ids["firewall"]
  route_subnet_ids = [
    module.network.subnet_ids["appsvc_int"],
    module.network.subnet_ids["ai_agent_int"],
    module.network.subnet_ids["build_agents"],
    module.network.subnet_ids["jumpbox"]
  ]
  depends_on_network = module.network
  tags               = local.tags
}

module "bastion" {
  source            = "./modules/bastion"
  name_prefix       = local.name_prefix
  location          = var.location
  resource_group    = module.rg.name
  bastion_subnet_id = module.network.subnet_ids["bastion"]
  tags              = local.tags
}

module "vm_jumpbox" {
  source         = "./modules/vm-jumpbox"
  name_prefix    = local.name_prefix
  location       = var.location
  resource_group = module.rg.name
  subnet_id      = module.network.subnet_ids["jumpbox"]
  ssh_public_key = var.ssh_public_key
  tags           = local.tags
}

module "vmss_build_agents" {
  source         = "./modules/vmss-build-agents"
  name_prefix    = local.name_prefix
  location       = var.location
  resource_group = module.rg.name
  subnet_id      = module.network.subnet_ids["build_agents"]
  ssh_public_key = var.ssh_public_key
  instances      = 1
  tags           = local.tags
}

module "app_gateway" {
  source         = "./modules/app-gateway"
  name_prefix    = local.name_prefix
  location       = var.location
  resource_group = module.rg.name
  subnet_id      = module.network.subnet_ids["appgw"]
  backend_fqdn = coalesce(
    var.backend_fqdn_override,
    try(module.appservice[0].default_hostname, null)
  )
  depends_on = [
    module.firewall,
    module.network
  ]
  tags = local.tags
}

module "uami" {
  source         = "./modules/managed-identity"
  name_prefix    = local.name_prefix
  location       = var.location
  resource_group = module.rg.name
  tags           = local.tags
}

module "aifoundry" {
  source            = "./modules/aifoundry"
  name_prefix       = local.name_prefix
  location          = var.location
  resource_group    = module.rg.name
  resource_group_id = module.rg.id

  # networking for private endpoint
  pe_subnet_id   = module.network.subnet_ids["private_ep"]
  private_dns_id = module.private_dns.zone_ids.openai

  # BYO stores (already deployed by your modules)
  cosmos_account_id  = module.cosmos.id
  search_service_id  = module.search.id
  storage_account_id = module.storage.id

  # model deployment in Foundry
  model_name         = var.openai.model_name
  model_version      = var.openai.model_version
  deployment_name    = var.openai.deployment_name
  depends_on_cosmos  = module.cosmos
  depends_on_search  = module.search
  depends_on_storage = module.storage

  tags = local.tags
}

module "openai" {
  count              = length(var.openai) == 0 ? 0 : 1
  source             = "./modules/openai"
  name_prefix        = local.name_prefix
  location           = var.openai.location != "" ? var.openai.location : var.location
  resource_group     = module.rg.name
  ai_agent_subnet_id = module.network.subnet_ids["ai_agent_int"]
  pe_subnet_id       = module.network.subnet_ids["private_ep"]
  private_dns_id     = module.private_dns.zone_ids.openai
  model_name         = var.openai.model_name
  model_version      = var.openai.model_version
  deployment_name    = var.openai.deployment_name
  tags               = local.tags
  depends_on_network = module.network
  depends_on_rg      = module.rg
  depends_on_dns     = module.private_dns
}
