output "volume_id" {
  description = "EBS volume ID restored from the recovery point."
  value       = local.volume_id
}

output "instance_id" {
  description = "EC2 instance ID of the restore worker."
  value       = aws_instance.restore.id
}

output "instance_private_ip" {
  description = "Private IP of the restore worker instance."
  value       = aws_instance.restore.private_ip
}

output "mount_point" {
  description = "Path where the restored volume is mounted inside the instance (external, read-only)."
  value       = "/mnt/restored"
}

output "connect" {
  description = "Open a shell on the restore worker via SSM Session Manager (no SSH key needed)."
  value       = "aws ssm start-session --target ${aws_instance.restore.id} --region ${var.region}"
}
