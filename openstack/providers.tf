# =============================================================================
# providers.tf — OpenStack okolina
# Autentikacija ide iz okoline (clouds.yaml / OS_* varijable) za stvarni
# plan/apply.
# =============================================================================
terraform {
  required_version = ">= 1.7.0"

  required_providers {
    openstack = {
      source  = "terraform-provider-openstack/openstack"
      version = "~> 3.0"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.6"
    }
    tls = {
      source  = "hashicorp/tls"
      version = "~> 4.0"
    }
    local = {
      source  = "hashicorp/local"
      version = "~> 2.5"
    }
  }
}

provider "openstack" {
  # region/auth iz env varijabli (OS_AUTH_URL, OS_USERNAME, ...) ili clouds.yaml
  region = var.region
}
