# ============================================================
# Provider and Backend Configuration
# ============================================================
# Backend is configured dynamically via -backend-config in
# the CI/CD pipeline (see .github/workflows/).
# ============================================================

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    azurerm = {
      source  = "hashicorp/azurerm"
      version = "~> 3.80"
    }
  }

  backend "azurerm" {}
}

provider "azurerm" {
  features {}
}
