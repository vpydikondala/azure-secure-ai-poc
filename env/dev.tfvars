project               = "aiagent"
env                   = "dev"
location              = "UK South"
backend_fqdn_override = "aiagent-dev-web.privatelink.azurewebsites.net"

# Tags must be valid HCL map syntax: key = "value", key2 = "value2"
tags = {
  owner = "VP"
  env   = "dev"
}
subscription_id = "4f537747-a9bb-4132-b2c6-3e62394ce9f6"
# Your SSH public key must be on ONE line
ssh_public_key = "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIJP8rf0oDYdwPfga2EWHbdn30K/LWC2TDZP4iHjouK6U pvbabu@yahoo.com"
enable_webapp = true

# Optional: enable Azure AI Foundry/OpenAI deployment
# If you don't want it, delete this whole block.
openai = {
  location        = "UK South"
  model_name      = "gpt-4o-mini"
  model_version   = "2024-07-18"
  deployment_name = "gpt4o-mini"
}
backend_fqdn = "aiagent-dev-web.privatelink.azurewebsites.net"
