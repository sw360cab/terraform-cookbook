# ── Restore via AWS Backup ────────────────────────────────────────────────────
# EBS recovery points in a custom (non-Default) vault are not directly usable as
# EC2 snapshots, so the volume is materialised with an AWS Backup restore job:
# restore.sh calls StartRestoreJob, polls to completion, and writes the new
# volume id to .volume_id, which is read back below.

locals {
  volume_id_file = "${path.module}/.volume_id"
}

resource "null_resource" "restore" {
  # Wait for the restore IAM role to propagate before StartRestoreJob.
  depends_on = [time_sleep.wait_for_role]

  triggers = {
    recovery_point    = var.recovery_point
    availability_zone = local.availability_zone
  }

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]
    command     = file("${path.module}/restore.sh")
    environment = {
      VAULT          = var.backup_vault_name
      RECOVERY_POINT = var.recovery_point
      ROLE_ARN       = aws_iam_role.restore.arn
      AZ             = local.availability_zone
      REGION         = var.region
      VOLUME_ID_FILE = local.volume_id_file
    }
  }
}

# Read the volume id the script wrote; depends_on defers the read until after
# the restore runs, so it all works in a single apply.
data "local_file" "volume_id" {
  filename   = local.volume_id_file
  depends_on = [null_resource.restore]
}

locals {
  volume_id = trimspace(data.local_file.volume_id.content)
}
