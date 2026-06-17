# Backup / Restore

Leverages AWS Backup to backup and restore EBS volumes using AWS backup service

## Backup

Creates an AWS Backup vault targeting specific EBS volumes resources (by tag).

## Restore

Given an AWS Backup recovery point (an EBS snapshot, in the same region):

- creates an EC2 instance running Linux
- restores the EBS volume natively from the recovery point snapshot
- attaches and mounts it as an external (non-root) disk, read-only, at `/mnt/restored`

Only `recovery_point` is required (the snapshot id `snap-…` or its full ARN):

```sh
cd restore
terraform init
terraform apply -var='recovery_point=snap-0abc123…'
```

The AWS region is a varialble too (defaults to `eu-west-1`), the AZ then defaults to that region's first AZ.

```sh
terraform apply -var='region=eu-north-1' -var='recovery_point=snap-0abc123…'
```

Access the instance via SSM Session Manager (no SSH key, no open ports) — the `connect` output prints the exact command:

```sh
aws ssm start-session --target <instance_id> --region <region>
```
