terraform {
  required_providers {
    tailscale = {
      source  = "tailscale/tailscale"
      version = "0.20.0"
    }
  }
}

provider "tailscale" {
  tailnet = var.tailscale_tailnet
  api_key = var.tailscale_api_key # to be rotated periodically
}

locals {
  jsonc_input = "${path.module}/acl.jsonc"
  json_acl = "${path.module}/acl.json"
}

resource "terraform_data" "clean_jsonc" {
  provisioner "local-exec" {
    # remove comments and empty lines from a .jsonc file
    command = "sed -e '/^[[:space:]]*\\/\\//d' -e '/^[[:space:]]*$/d' ${local.jsonc_input} > ${local.json_acl}"
  }
}

data "local_file" "acl" {
  filename = "${local.json_acl}"
  depends_on = [ terraform_data.clean_jsonc ]
}

output "acl_out" {
  value = jsondecode(data.local_file.acl.content)
}
