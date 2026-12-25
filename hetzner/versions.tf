terraform {
  required_version = ">= 1.5"

  required_providers {
    hcloud = {
      source  = "hetznercloud/hcloud"
      version = "~> 1.72"
    }
  }
}

# Reads the API token from the HCLOUD_TOKEN environment variable.
provider "hcloud" {}
