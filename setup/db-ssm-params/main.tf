data "aws_caller_identity" "current" {}
data "aws_partition" "current" {}

# Customer managed key for the project parameters, the target database, and AWS DMS.
# The pipeline roles get access to this key through their IAM policies.
resource "aws_kms_key" "this" {
  description             = "Encrypts the database migration parameters, the target database, and AWS DMS resources"
  deletion_window_in_days = var.kms_deletion_window_in_days
  enable_key_rotation     = true
  policy                  = data.aws_iam_policy_document.kms_key_policy.json
}

# Standard default key policy: IAM policies in this account control access to the key.
# In a key policy, Resource "*" refers only to this key.
data "aws_iam_policy_document" "kms_key_policy" {
  statement {
    sid       = "EnableIAMPoliciesInThisAccount"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:${data.aws_partition.current.partition}:iam::${data.aws_caller_identity.current.account_id}:root"]
    }

    condition {
      test     = "StringEquals"
      variable = "kms:CallerAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_kms_alias" "this" {
  name          = "alias/${var.key_alias}"
  target_key_id = aws_kms_key.this.key_id
}

resource "aws_ssm_parameter" "environment" {
  name   = "${var.ssm_prefix}/target/environment"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_environment
}

# Enhanced Monitoring role for the target DB instance. It is created here (by an administrator)
# so that the provisioning pipeline only needs iam:PassRole for this one role.
data "aws_iam_policy_document" "rds_monitoring_assume" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]
    principals {
      type        = "Service"
      identifiers = ["monitoring.rds.amazonaws.com"]
    }
    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_iam_role" "rds_monitoring" {
  name               = var.rds_monitoring_role_name
  assume_role_policy = data.aws_iam_policy_document.rds_monitoring_assume.json
}

resource "aws_iam_role_policy_attachment" "rds_monitoring" {
  role       = aws_iam_role.rds_monitoring.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/service-role/AmazonRDSEnhancedMonitoringRole"
}
