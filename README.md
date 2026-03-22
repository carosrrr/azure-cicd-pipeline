# Azure CI/CD Pipeline with GitHub Actions

A complete CI/CD pipeline that automates Terraform infrastructure deployments to Azure using GitHub Actions. Features multi-environment support (dev/prod), plan approvals, drift detection, and automated security scanning.

## Pipeline Overview

```
Developer pushes code
        |
        v
+-------------------+
|   Lint & Validate |  <-- terraform fmt, validate, tflint
+-------------------+
        |
        v
+-------------------+
|   Security Scan   |  <-- tfsec / checkov
+-------------------+
        |
        v
+-------------------+
|   Terraform Plan  |  <-- Shows what will change
+-------------------+
        |
        v (PR comment with plan output)
+-------------------+
|   Manual Approval |  <-- Required for prod
+-------------------+
        |
        v
+-------------------+
|  Terraform Apply  |  <-- Deploys infrastructure
+-------------------+
        |
        v
+-------------------+
|  Post-Deploy Test |  <-- Verify resources exist
+-------------------+
```

## Workflows

### 1. `terraform-plan.yml` (Runs on Pull Requests)
- Validates Terraform syntax and formatting
- Runs security scan with tfsec
- Executes `terraform plan`
- Posts the plan output as a PR comment for review

### 2. `terraform-apply.yml` (Runs on merge to main)
- Runs plan one more time
- For dev: auto-applies
- For prod: requires manual approval in GitHub Environment
- Runs post-deploy validation
- Posts deployment summary

### 3. `drift-detection.yml` (Scheduled - weekly)
- Runs `terraform plan` on a schedule
- Detects configuration drift (manual changes in Azure Portal)
- Creates a GitHub Issue if drift is found

## Project Structure

```
azure-cicd-pipeline/
|
+-- .github/
|   +-- workflows/
|       +-- terraform-plan.yml       # PR validation pipeline
|       +-- terraform-apply.yml      # Deploy on merge
|       +-- drift-detection.yml      # Weekly drift check
|
+-- terraform/
|   +-- main.tf                      # Infrastructure code
|   +-- variables.tf
|   +-- outputs.tf
|   +-- providers.tf
|   +-- environments/
|       +-- dev.tfvars
|       +-- prod.tfvars
|
+-- scripts/
|   +-- validate-deployment.sh       # Post-deploy checks
|
+-- docs/
|   +-- setup-guide.md               # How to configure the pipeline
|
+-- .gitignore
+-- LICENSE
+-- README.md
```

## Prerequisites

### Azure Setup

1. An Azure subscription
2. A Service Principal for GitHub Actions:

```bash
az ad sp create-for-rbac --name "github-actions-terraform" \
  --role Contributor \
  --scopes /subscriptions/YOUR-SUBSCRIPTION-ID \
  --sdk-auth
```

3. An Azure Storage Account for Terraform remote state:

```bash
az group create --name rg-terraform-state --location eastus

az storage account create \
  --name stterraformstate$(openssl rand -hex 4) \
  --resource-group rg-terraform-state \
  --sku Standard_LRS

az storage container create \
  --name tfstate \
  --account-name YOUR-STORAGE-ACCOUNT-NAME
```

### GitHub Setup

Add these secrets in your repo (Settings > Secrets and variables > Actions):

| Secret | Value |
|--------|-------|
| `AZURE_CLIENT_ID` | Service Principal app ID |
| `AZURE_CLIENT_SECRET` | Service Principal password |
| `AZURE_SUBSCRIPTION_ID` | Your Azure subscription ID |
| `AZURE_TENANT_ID` | Your Azure AD tenant ID |
| `TF_STATE_STORAGE_ACCOUNT` | State storage account name |
| `TF_STATE_RESOURCE_GROUP` | `rg-terraform-state` |

### GitHub Environments

Create two environments in Settings > Environments:
- **dev** - No protection rules
- **prod** - Add "Required reviewers" (yourself or a teammate)

## Usage

### Deploy to Dev

1. Create a branch: `git checkout -b feature/add-vm`
2. Make changes to Terraform files
3. Push and create a Pull Request
4. Pipeline runs lint, security scan, and plan
5. Review the plan in the PR comment
6. Merge the PR
7. Dev auto-deploys

### Deploy to Prod

1. After dev is verified, the prod job runs
2. Pipeline waits for manual approval (GitHub Environment protection)
3. Approve in the GitHub Actions UI
4. Prod deploys

### Detect Drift

The drift detection workflow runs weekly (Monday 8 AM UTC). If someone made manual changes in Azure Portal that don't match the Terraform code, it creates a GitHub Issue with the diff.

## What You'll Learn

- GitHub Actions workflow syntax (YAML)
- Multi-stage pipelines with dependencies
- Environment-based approvals
- Terraform in CI/CD (init, plan, apply)
- Remote state management
- Infrastructure security scanning
- Drift detection strategies

## License

MIT License - see [LICENSE](LICENSE) for details.

## Author

**Caio Santana** - IT Infrastructure & Cloud Engineer
- [LinkedIn](https://www.linkedin.com/in/caiosantana/)
- [GitHub](https://github.com/carosrrr)
- [Portfolio](https://carosrrr.github.io)
