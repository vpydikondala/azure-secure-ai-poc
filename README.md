# Azure Secure AI PoC – Terraform + GitHub Actions

This repo is a **proof of concept (PoC)** for deploying a secure, private-networked AI solution on **Azure** using **modular Terraform** and optional **GitHub Actions CI/CD**.

---

## 📐 Architecture (what’s deployed)

The project provisions (all modular):

- **Resource Group**
- **Virtual Network (VNet)** with subnets:
  - `appgw` (Application Gateway WAF v2)
  - `appsvc_int` (App Service integration)
  - `private_ep` (Private Endpoints)
  - `ai_agent_int` (AI Agent / Foundry private access)
  - `firewall` (Azure Firewall)
  - `bastion` (Azure Bastion)
  - `build_agents` (VMSS build agents)
  - `jumpbox` (Linux VM)
- **DDoS Protection Plan** (attached to VNet)
- **Private DNS zones** with VNet links:
  - `privatelink.vaultcore.azure.net`
  - `privatelink.blob.core.windows.net`
  - `privatelink.azurewebsites.net`
  - `privatelink.search.windows.net`
  - `privatelink.documents.azure.com`
  - `privatelink.openai.azure.com`
- **Key Vault** (network ACLs enabled, MSI access granted)
- **Storage Account** (knowledge store, PE optional)
- **Azure App Service (Linux)** + Plan + VNet integration + Private Endpoint
- **Application Insights + Log Analytics**
- **Cosmos DB** (serverless, free tier) + DB + container + Private Endpoint
- **Azure Cognitive Search** + Private Endpoint
- **Azure Firewall** + Route Table associations
- **Azure Bastion** + Public IP
- **Jumpbox VM** (Ubuntu) in private subnet
- **VMSS Build Agents** (placeholder for CI/CD runners)
- **Application Gateway (WAF v2)** fronting the Web App (HTTP in PoC; switch to HTTPS for production)
- **Managed Identity (UAMI)** for agent/service workloads
- **Azure AI Foundry Account** (instead of plain Azure OpenAI) with:
  - Project
  - Connections to Storage, Cosmos, and Search
  - Example GPT-4o mini model deployment
- **Diagnostics Module** – routes logs & metrics from App Gateway, Firewall, Key Vault, Storage, Cosmos, Search, and Web App into Log Analytics (centralized Azure Monitor)

---

## 🛠️ Prerequisites

- [Terraform](https://developer.hashicorp.com/terraform/downloads) >= 1.5  
- [Azure CLI](https://learn.microsoft.com/cli/azure/install-azure-cli) >= 2.54  
- [Git](https://git-scm.com/)  
- Azure subscription with Contributor role  
- Approved access for **Azure AI Foundry** in your region (if not, disable `aifoundry` in `main.tf`)

---

## 🚀 Local Deployment (default: local state)

For a simple PoC, run everything from your laptop:

```bash
# Clone repo
git clone <this-repo> azure-secure-ai-poc
cd azure-secure-ai-poc/infra

# Login to Azure
az login
az account set --subscription "<SUBSCRIPTION_ID>"

# Edit your environment vars
nano env/dev.tfvars   # set ssh_public_key and (optionally) model details

# Init & apply
terraform init
terraform apply -var-file=env/dev.tfvars
Verify
Outputs:

appgw_public_url → Application Gateway public URL (HTTP PoC)

app_default_hostname → App Service FQDN

aifoundry_endpoint → Foundry endpoint

Test from Jumpbox via Bastion:

nslookup <webapp>.azurewebsites.net
curl http://<webapp>.azurewebsites.net
Cleanup

terraform destroy -var-file=env/dev.tfvars
📦 Remote State (Azure Storage backend)
If you want shared/team state:

RG="tfstate-rg"; LOC="UK South"; SA="tfs$RANDOM$RANDOM"; CONTAINER="tfstate"
az group create -n $RG -l $LOC
az storage account create -g $RG -n $SA -l $LOC --sku Standard_LRS --min-tls-version TLS1_2 --allow-blob-public-access false
az storage container create --name $CONTAINER --account-name $SA
Create backend-dev.hcl:

resource_group_name  = "tfstate-rg"
storage_account_name = "<your SA>"
container_name       = "tfstate"
key                  = "dev.terraform.tfstate"
Re-init:

terraform init -migrate-state -backend-config=backend-dev.hcl
🔄 GitHub Actions CI/CD (with remote state)
This repo includes:

.github/workflows/terraform-cicd.yml →

Plan on PRs

Apply on push to main (dev)

Apply on push to prod (prod, environment approval required)

.github/workflows/terraform-destroy.yml → manual destroy job

Setup OIDC auth

APP_NAME="github-terraform-oidc"
az ad app create --display-name "$APP_NAME"
APP_ID=$(az ad app list --display-name "$APP_NAME" --query "[0].appId" -o tsv)
SP_ID=$(az ad sp create --id "$APP_ID" --query id -o tsv)

SUB="<SUBSCRIPTION_ID>"
TENANT_ID=$(az account show --query tenantId -o tsv)
az role assignment create --assignee $SP_ID --role "Contributor" --subscription $SUB

# federated credential for repo
ORG="your-org"; REPO="your-repo"
az ad app federated-credential create --id "$APP_ID" --parameters '{
  "name": "github-actions-main",
  "issuer": "https://token.actions.githubusercontent.com",
  "subject": "repo:'"$ORG"'/'"$REPO"':ref:refs/heads/main",
  "audiences": ["api://AzureADTokenExchange"]
}'
Add repo secrets:

AZURE_TENANT_ID = $TENANT_ID

AZURE_SUBSCRIPTION_ID = $SUB

AZURE_CLIENT_ID = $APP_ID

🔐 Security & Secrets
Azure OIDC → no client secrets required

Terraform variables → keep sensitive values in Key Vault, not hard-coded

.gitignore excludes:

.terraform/, *.tfstate*, *.tfplan, override.tf*, crash logs

env/dev.tfvars can contain secrets → consider ignoring it and using dev.tfvars.example

📋 Contributor Run-Book
Clone repo

az login + set subscription

cd infra && terraform init

terraform apply -var-file=env/dev.tfvars

Test endpoints / Bastion access

terraform destroy -var-file=env/dev.tfvars when done

⚠️ Notes & Next Steps
App Gateway is HTTP for simplicity — enable HTTPS + Key Vault cert in production.

Azure Firewall rule allows outbound 80/443 — lock it down further for real use.

Build Agents VMSS is placeholder only — install self-hosted runners if needed.

AI Foundry Agent Service: Terraform sets up account, project, and connections. Agent creation/config is via Foundry Studio/REST/SDK.

Diagnostics: Logs/metrics flow into Log Analytics. Explore with KQL queries in the portal.

🧹 Cleanup
For dev PoC environments, don’t forget to destroy to avoid costs:

cd infra
terraform destroy -var-file=env/dev.tfvars