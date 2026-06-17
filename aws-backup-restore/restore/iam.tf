# ── IAM role ──────────────────────────────────────────────────────────────────
# A single role assumed by BOTH AWS Backup (to run the restore job) and EC2 (for
# the instance's SSM access), carrying the two managed policies each needs.

resource "aws_iam_role" "restore" {
  name = "ebs-restore-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = ["backup.amazonaws.com", "ec2.amazonaws.com"] }
      Action    = "sts:AssumeRole"
    }]
  })
}

# Lets AWS Backup perform the restore.
resource "aws_iam_role_policy_attachment" "restore_backup" {
  role       = aws_iam_role.restore.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}

# Lets the instance be reached via SSM Session Manager (no SSH key needed).
resource "aws_iam_role_policy_attachment" "restore_ssm" {
  role       = aws_iam_role.restore.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Let IAM propagate before StartRestoreJob tries to assume the role.
resource "time_sleep" "wait_for_role" {
  depends_on = [
    aws_iam_role.restore,
    aws_iam_role_policy_attachment.restore_backup,
  ]
  create_duration = "30s"
}

resource "aws_iam_instance_profile" "restore" {
  name = "ebs-restore-instance-profile-2"
  role = aws_iam_role.restore.name
}
