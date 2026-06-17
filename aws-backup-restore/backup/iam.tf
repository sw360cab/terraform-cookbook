####################################################
################ IAM (AWS Backup role) #############
####################################################
# Service role assumed by AWS Backup to back up (and
# restore) the tagged EBS volumes. Created and owned by
# this stack instead of being looked up.

# Trust policy: allow the AWS Backup service to assume the role.
data "aws_iam_policy_document" "backup_assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["backup.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "ebs_backup" {
  name               = "ebs-backup-role"
  assume_role_policy = data.aws_iam_policy_document.backup_assume_role.json

  tags = {
    Project   = var.project
    CreatedBy = "terraform"
  }
}

# AWS-managed policies for the backup and restore operations.
resource "aws_iam_role_policy_attachment" "backup" {
  role       = aws_iam_role.ebs_backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForBackup"
}

resource "aws_iam_role_policy_attachment" "restore" {
  role       = aws_iam_role.ebs_backup.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSBackupServiceRolePolicyForRestores"
}
