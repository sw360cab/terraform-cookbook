# EC2 Ansible

- Generates an AWS EC2 instance with Terraform
- Outputs an `Ansible inventory` file
- Allows running Ansible to install specific / basic software
- (opt.) Create and install a Tailscale device

## Why Terraform ?

Terraform is one of the reference technologies for provisioning using a IaC (Infrastructure as Code) approach.
It is declarative and employs the HCL language (`Hashicorp configuration language`).

## What about Ansible ?

It is possible to leverage the best of both worlds, adopting a hybrid approach:
> Terraform for infrastructure provisioning, Ansible for post-provisioning tasks.

Terraform output variables can be used as input in Ansible.

## Terraform

- set EC2 instance name and target VPC

```sh
export TF_VAR_ec2_name=<instance_name>
export TF_VAR_vpc_id=<vpc-id>
export TF_VAR_key_pair=<key-name>
```

> **Key pair:** provide the key name **without** the `.pem` extension. Terraform appends `.pem` itself when building the SSH login command and the Ansible
> inventory (e.g. `key_pair = "godev"` → `godev.pem`). The matching
> `<key-name>.pem` file must be placed under `ansible/inventories/keys`.

The public subnets are discovered automatically from the VPC (route tables with a `0.0.0.0/0` route to an internet gateway), and the VPC's default security group is used unless an override is provided with `TF_VAR_vpc_sg_ids='["sg-...","sg-..."]'`.

- Run Terraform (`terraform` sub folder)

```sh
terraform init
terraform plan
terraform apply -auto-approve
```

## Inputs / Outputs

### Input variables

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | :---: |
| `ec2_name` | Name of the EC2 instance. | `string` | — | yes |
| `key_pair` | SSH key pair name, **without** the `.pem` extension. | `string` | `"gnodev"` | no |
| `region` | AWS region where resources are provisioned. | `string` | `"eu-west-1"` | no |
| `ami` | Instance AMI. | `string` | `ami-03cc8375791cb8bcf` (Ubuntu 24.04) | no |
| `instance_type` | EC2 instance type. | `string` | `"t3.small"` | no |
| `subnet_id` | Candidate (public) subnet IDs; one is picked at random. | `list(string)` | two `subnet-…` IDs | no |
| `vpc_sg_ids` | Security groups attached to the instance. | `list(string)` | two `sg-…` IDs | no |

### Outputs

| Name | Description |
| --- | --- |
| `public_ssh_login` | Ready-to-run `ssh -i <key>.pem -l ubuntu <public-ip>` login command for the instance. |

### Tailscale

This optional sub-stack (`terraform/tailscale`) generates a pre-authorized Tailscale auth key and writes it to `ansible/env/.env`.
Ansible then employs that key to install Tailscale on the EC2 instance and join it to your tailnet (disable via `install_tailscale: false`).

- set Tailscale API Key

The Api Key for Tailscale should be generated at

```text
_Admin Panel_ > _Settings_ > _Keys_ > _API access tokens_
```

and updated before running terraform plan.

```sh
export TF_VAR_tailscale_tailnet=<Tailnet name>
export TF_VAR_tailscale_api_key=<tailscale-api-key>
```

- (Alt.) Create `secret.auto.tfvars` under `terraform/tailscale`

```sh
tailscale_tailnet="tailscale_tailnet"
tailscale_api_key="tailscale-api-key"
```

- Run Terraform (`terraform/tailscale` sub folder)

```sh
terraform init
terraform plan
terraform apply -auto-approve
```

## Ansible

- Add the pem file into `ansible/inventories/keys`

- Run Playbook (from `ansible/` folder)

```sh
ansible-playbook -i ./inventories/inventory.ini ./playbooks/setup.yaml
```

- (Alt.) Run Playbook when Tailscale is enabled (from `ansible/` folder)

```sh
ansible-playbook -i ./inventories/inventory.ini ./playbooks/setup.yaml -e install_tailscale=true -e tailscale_auth_key="$(cat ./env/.env)"
```

## Cleanup

- Disable `Termination protection` of the instance

- Destroy resources

```sh
terraform destroy --auto-approve
```
