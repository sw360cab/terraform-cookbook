# Terraform Cookbook

A collection of Terraform recipes I have used so far.

- `eks`: Create a full EKS cluster from the VPC up to customizable Node Groups
- `ec2-ansible`: Create a simple EC2 instance and install software using Ansible

## Tf in a Nutshell

### Commands

Terraform provisioning passes through 3 phases:

- `init`; setups the provisioning environment, downloading required providers (such as AWS)
- `plan`; prepares and verifies all the provisioning steps checking all required input values status
- `apply`; effectively performs the provisioning steps prepared in the previous phase

Other useful commands:

- `validate`; validates the syntax of the tf files
- `fmt`; formats text of structures in tf files
- `output`; shows output once provisioning has been applied
- `destroy`; forcefully and permanently deletes all the resources created by the plan

### Concepts

- The file `terraform.tfstate` records the current state of the infra, which is the base to reconcile
- Terraform automatically recognizes files containing variables values with the following filename convention,terraform.tfvars(.json) / *auto.tfvars(.json)
- Terraform `modules` can be defined as reusable libraries

### Running

- Classic sequence of Terraform commands

```bash
terraform init
terraform plan
terraform apply -auto-approve
```

## Terraform Tips

### importing a resource in a for-each loop

```bash
terraform import 'aws_eks_addon.addons["coredns"]' testX-cluster:coredns
```

### show raw output of a specific output variable

```bash
terraform output -raw kube-config
```
