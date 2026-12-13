# Azure Workload Identity Federation (OIDC) Setup

## Overview
Both **Azure DevOps Service Connections** and **GitHub Actions** authenticate to Microsoft Entra ID using **OpenID Connect (OIDC)** federated identity credentials, eliminating stored client secrets.

## 1. Create User-Assigned Managed Identity or App Registration
```bash
az identity create \
  --name id-devsecops-cicd \
  --resource-group rg-platform-identity \
  --location centralindia
```

## 2. Assign Least-Privilege Azure RBAC
Grant `Contributor` and `User Access Administrator` (scoped to target landing zone resource groups/subscriptions).

## 3. Add Federated Credential for GitHub Actions
```bash
az identity federated-credential create \
  --name github-prod-env \
  --identity-name id-devsecops-cicd \
  --resource-group rg-platform-identity \
  --issuer "https://token.actions.githubusercontent.com" \
  --subject "repo:girraj-720/azure-enterprise-landing-zone:environment:prod" \
  --audiences "api://AzureADTokenExchange"
```

## 4. Configure Azure DevOps Workload Identity Service Connection
1. In Azure DevOps Project Settings -> **Service connections** -> **New service connection** -> **Azure Resource Manager**.
2. Choose **Workload Identity federation (automatic or manual)**.
3. Reference the service connection name (`sc-azure-oidc-dev`, `sc-azure-oidc-uat`, `sc-azure-oidc-prod`) in `azure-pipelines/azure-pipelines.yml`.
