# Backup / Restore

Leverages AWS Backup to backup and restore EBS volumes using AWS backup service

## Backup

Creates an AWS Backup vault targeting specific EBS volumes resources (by tag).

## Restore

Given an AWS Backup recovery point (an EBS snapshot, in the same region):

- creates an EC2 instance running Linux
- restores the EBS volume natively from the recovery point snapshot
- attaches and mounts it as an external (non-root) disk, read-only, at `/mnt/restored`

### Input

| Name | Description | Type | Default | Required |
| --- | --- | --- | --- | :---: |
| `recovery_point` | ARN of the AWS Backup recovery point to restore (must be in the same region). | `string` | — | yes |
| `backup_vault_name` | Vault holding the recovery point. Override for a custom vault. | `string` | `"Default"` | no |
| `region` | AWS region to operate in. | `string` | `"eu-west-1"` | no |
| `instance_type` | EC2 instance type for the restore worker. | `string` | `"t3.micro"` | no |
| `availability_zone` | AZ to restore the volume into. The region's first AZ when empty. | `string` | `""` | no |

### Running

#### Using Default Backup Vault

If the `Backup Vault` is `Default` in the `eu-west-1` region, nly `recovery_point` is required (the snapshot id `snap-…` or its full ARN):

```sh
cd restore
terraform init
terraform apply --auto-approve -var='recovery_point=snap-0abc123...'
```

Othwerise both `backup-vault-name` and `region` must be specified:

```sh
terraform apply --auto-approve\
  -var='region=eu-north-1' \
  -var='backup_vault_name=<backup_vault_name>' \
  -var='recovery_point=snap-0abc123...'
```

### Test

- Print the `connect` output via

```sh
terraform output -raw connect
```

- Access the instance via SSM Session Manager, using the output from above:

```sh
aws ssm start-session --target <instance_id> --region <region>
```
