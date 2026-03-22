# Setup Guide

Step-by-step instructions to configure the CI/CD pipeline.

## 1. Create Azure Service Principal

The pipeline needs an identity to authenticate with Azure:

```bash
az login

az ad sp create-for-rbac --name "github-actions-terraform" \
  --role Contributor \
  --scopes /subscriptions/YOUR-SUBSCRIPTION-ID \
  --sdk-auth
```

Save the JSON output. You'll need the values for GitHub secrets.

## 2. Create Terraform State Storage

Terraform needs a remote backend to store its state file (so the pipeline knows what already exists):

```bash
# Create resource group for state
az group create --name rg-terraform-state --location eastus

# Create storage account (name must be globally unique)
STORAGE_NAME="stterraformstate$(openssl rand -hex 4)"
az storage account create \
  --name $STORAGE_NAME \
  --resource-group rg-terraform-state \
  --sku Standard_LRS \
  --min-tls-version TLS1_2

# Create blob container
az storage container create \
  --name tfstate \
  --account-name $STORAGE_NAME

echo "Storage account name: $STORAGE_NAME"
```

## 3. Configure GitHub Secrets

Go to your repository: Settings > Secrets and variables > Actions > New repository secret

Add these secrets:

| Secret Name | Where to find it |
|-------------|-----------------|
| `AZURE_CLIENT_ID` | `appId` from the service principal JSON |
| `AZURE_CLIENT_SECRET` | `password` from the service principal JSON |
| `AZURE_SUBSCRIPTION_ID` | `subscriptionId` from the JSON |
| `AZURE_TENANT_ID` | `tenantId` from the JSON |
| `TF_STATE_STORAGE_ACCOUNT` | The storage account name from step 2 |
| `TF_STATE_RESOURCE_GROUP` | `rg-terraform-state` |

## 4. Configure GitHub Environments

Go to: Settings > Environments

### Create "dev" environment
- No protection rules needed

### Create "prod" environment
- Check "Required reviewers"
- Add yourself (or your team lead) as a required reviewer
- This means prod deployments will wait for manual approval

## 5. Test the Pipeline

```bash
# Create a branch
git checkout -b test/pipeline

# Make a small change to terraform/main.tf (add a tag, for example)

# Push and create a PR
git add .
git commit -m "test: trigger pipeline"
git push origin test/pipeline
```

Then go to GitHub and create a Pull Request. You should see:
1. Terraform Plan workflow starts automatically
2. Validation results posted as a PR comment
3. Plan output posted for both dev and prod

Merge the PR and watch:
1. Dev deploys automatically
2. Prod waits for your approval
3. After approval, prod deploys

## Troubleshooting

**Pipeline fails at "Azure Login"**
Check that all 4 Azure secrets are correctly set in GitHub.

**"Error: backend initialization required"**
The state storage account doesn't exist or the secrets are wrong. Verify step 2.

**"Error: Insufficient permissions"**
The Service Principal needs Contributor role on the subscription. Re-run the `az ad sp create-for-rbac` command.

**Drift detection creates too many issues**
Adjust the cron schedule in `.github/workflows/drift-detection.yml` or add filters for known acceptable drift.
