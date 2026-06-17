# Backup / Restore

Leverages AWS Backup to backup and restore EBS volumes using AWS backup service

## Backup

Creates an AWS Backup vault targeting specific EBS volumes resources (by tag).

## Restore

Given a AWS Backup vault

- creates an EC2 instance running Linux
- restores the backup an EBS volume
- mounts the EBS volume as external disc into the EC@ instance
