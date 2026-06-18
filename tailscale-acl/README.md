# Tailscale Terraform Provisioner

- Generates and updates ACL for a given Tailscale network

> Backup in advance from the Tailscale admin panel

## Terraform

- export Tailnet name and Tailscale Api Key

```sh
export TF_VAR_tailnet=<tailnet_name>
export TF_VAR_tailscale_api_key=<tailscale_api_key>
```

- Run Terraform Plan

```sh
terraform init
terraform plan
```

- Verify what will be applied in the `./acl.json` file

- Apply Terraform Plan

```sh
terraform apply -auto-approve
```

### Tailscale API Key

The Api Key for Tailscale should be generated daily at
_Admin Panel_ > _Settings_ > _Keys_ > _API access tokens_

and updated before running terraform plan.

### Use Grants

- [Migrate from ACLs to grants · Tailscale Docs](https://tailscale.com/kb/1542/grants-migration "Migrate from ACLs to grants · Tailscale Docs")
