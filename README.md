# Azure DevSecOps & CI/CD Pipeline Automation

[![Azure DevOps](https://img.shields.io/badge/Azure%20DevOps-YAML%20Pipelines-0078D7?style=for-the-badge&logo=azuredevops&logoColor=white)](./azure-pipelines/azure-pipelines.yml)
[![GitHub Actions](https://img.shields.io/badge/GitHub%20Actions-OIDC%20Workflows-2088FF?style=for-the-badge&logo=githubactions&logoColor=white)](./github-actions/workflows/devsecops-iac-ci.yml)
[![Security](https://img.shields.io/badge/SecOps-Checkov%20%7C%20Trivy%20%7C%20Gitleaks-10B981?style=for-the-badge)](./azure-pipelines/templates/tf-validate-security.yml)
[![FinOps](https://img.shields.io/badge/Cost%20Gate-Infracost-8B5CF6?style=for-the-badge)](./infracost.yml)

Enterprise **DevSecOps CI/CD Automation Framework** for Terraform infrastructure on Microsoft Azure, supporting both **Azure DevOps Multi-Stage YAML Pipelines** and **GitHub Actions** authenticated via **Azure Workload Identity Federation (OIDC)**.

---

## Pipeline Architecture & Security Gates

```mermaid
flowchart LR
    PR["Pull Request / Commit"] --> VAL["Stage 1: Terraform fmt, init & validate"]
    VAL --> SEC["Stage 2: Checkov, Trivy & Gitleaks"]
    SEC --> COST["Stage 3: Infracost Diff & Budget Check"]
    COST --> DEV["Stage 4: Plan & Apply (Dev)"]
    DEV --> UAT["Stage 5: Plan & Apply (UAT)"]
    UAT --> GATE{"Prod Approval & Security Gate"}
    GATE --> PROD["Stage 6: Plan & Apply (Prod)"]
    PROD --> REPORT["Deployment Report & Webhook Notification"]
    DRIFT["Scheduled Cron"] --> DRIFT_CHK["Terraform Drift Detection (-detailed-exitcode)"]
```

---

## Key Capabilities

- **Multi-Stage Azure DevOps YAML & Reusable Templates:** Parameterized templates for validation/security, Infracost estimation, and environment-scoped plan/apply stages.
- **Shift-Left Security Scanning:** Integrated **Checkov** (IaC policy compliance), **Trivy** (misconfiguration & config scanning), and **Gitleaks** (secret detection).
- **Pre-Deployment Cost Visibility:** Automated **Infracost** breakdown across `dev`, `uat`, and `prod` environments.
- **Environment Promotion & Prod Gates:** Sequential promotion (`dev` -> `uat` -> `prod`) with Azure DevOps Environment / GitHub Environment manual approvals.
- **Workload Identity Federation (OIDC):** Passwordless authentication to Azure without client secrets.
- **Automated Drift Detection:** Scheduled Azure DevOps & GitHub Actions workflows detecting out-of-band infrastructure changes (`terraform plan -detailed-exitcode`).
- **Notifications & Reporting:** PowerShell notification and Markdown deployment summary generator (`scripts/notify-deployment.ps1`).

---

## Repository Structure

```text
azure-devsecops-cicd-automation/
├── .checkov.yml
├── .gitleaks.toml
├── .gitignore
├── infracost.yml
├── README.md
├── github-actions/
│   └── workflows/
│       ├── devsecops-iac-ci.yml
│       └── terraform-drift-check.yml
├── azure-pipelines/
│   ├── azure-pipelines.yml
│   ├── drift-detection.yml
│   └── templates/
│       ├── tf-cost-estimation.yml
│       ├── tf-deploy-stage.yml
│       └── tf-validate-security.yml
├── docs/
│   └── workload-identity-federation.md
└── scripts/
    └── notify-deployment.ps1
```

---

## Quick Start

### 1. Configure Azure Workload Identity Federation (OIDC)
Follow [docs/workload-identity-federation.md](./docs/workload-identity-federation.md) to configure federated credentials and set:
- `AZURE_CLIENT_ID`
- `AZURE_TENANT_ID`
- `AZURE_SUBSCRIPTION_ID`
- `INFRACOST_API_KEY` (optional for cost diffs)

### 2. Run Local Security & Format Checks
```bash
gitleaks detect --config .gitleaks.toml --source .
checkov -d . --config-file .checkov.yml
trivy config .
```

### 3. Enable GitHub Actions & Trigger Drift Detection
Copy `github-actions/workflows/*.yml` into `.github/workflows/` (requires a token or user with `Workflows: Read & write` scope), then run the `Terraform Drift Detection` workflow in GitHub Actions or `azure-pipelines/drift-detection.yml` in Azure DevOps.
