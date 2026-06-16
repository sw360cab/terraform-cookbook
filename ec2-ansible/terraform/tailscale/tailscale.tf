terraform {
  required_providers {
    tailscale = {
      source  = "tailscale/tailscale"
      version = "~> 0.20"
    }
  }
}

provider "tailscale" {
  tailnet = var.tailscale_tailnet
  api_key = var.tailscale_api_key
}

resource "tailscale_tailnet_key" "ts_generate_auth_key" {
  reusable      = false
  ephemeral     = true
  # DOES NOT require device to be manually APPPROVED by Tailscale Admin
  preauthorized = true
  expiry        = 604800 # 7 days
  tags          = var.tailscale_tags
}

resource "local_file" "tailscale_auth_key" {
  content  = tailscale_tailnet_key.ts_generate_auth_key.key
  filename = "../../ansible/env/.env"
}
