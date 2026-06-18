resource "aws_backup_vault" "the_vault" {
  name = "${var.project}-backup-vault"
}

resource "aws_backup_plan" "ebs_backup" {
  name = "${var.project}-backup-plan"

  rule {
    rule_name         = "${var.project}-backup-rule"
    target_vault_name = aws_backup_vault.the_vault.name
    schedule          = "cron(0 4 * * ? *)"

    start_window      = 60
    completion_window = 120
    lifecycle {
      cold_storage_after = 10
      delete_after       = 100
    }
  }
}

resource "aws_backup_selection" "ebs_tagged_resources" {
  name         = "${var.project}-backup-selection"
  iam_role_arn = aws_iam_role.ebs_backup.arn
  plan_id      = aws_backup_plan.ebs_backup.id
  resources    = ["arn:aws:ec2:*:*:volume/*"]

  condition {
    string_equals {
      key   = "aws:ResourceTag/Project"
      value = var.project
    }
  }

  depends_on = [
    aws_backup_plan.ebs_backup,
    # Role's managed policies must be attached before AWS Backup uses it.
    aws_iam_role_policy_attachment.backup,
    aws_iam_role_policy_attachment.restore
  ]
}
