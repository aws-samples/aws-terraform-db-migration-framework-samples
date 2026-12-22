locals {
  account_id = data.aws_caller_identity.current.account_id
  partition  = data.aws_partition.current.partition
}

resource "aws_kms_key" "encryption_key" {
  description             = "Encrypts the CodePipeline artifacts and CodeBuild output of this project"
  deletion_window_in_days = 10
  policy                  = data.aws_iam_policy_document.kms_key_policy_doc.json
  enable_key_rotation     = true
  tags                    = var.tags
}

# Key policy. In a key policy, Resource "*" refers only to this KMS key.
data "aws_iam_policy_document" "kms_key_policy_doc" {
  # Standard default statement: lets IAM policies in this account control access to the key,
  # including key administration. This prevents the key from becoming unmanageable.
  statement {
    sid       = "EnableIAMPoliciesInThisAccount"
    effect    = "Allow"
    actions   = ["kms:*"]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = ["arn:${local.partition}:iam::${local.account_id}:root"]
    }

    condition {
      test     = "StringEquals"
      variable = "kms:CallerAccount"
      values   = [local.account_id]
    }
  }

  # Optional separate key administrators (no data-plane access).
  dynamic "statement" {
    for_each = length(var.key_admin_principal_arns) > 0 ? [1] : []
    content {
      sid    = "AllowKeyAdministration"
      effect = "Allow"
      actions = [
        "kms:CancelKeyDeletion",
        "kms:Create*",
        "kms:Delete*",
        "kms:Describe*",
        "kms:Disable*",
        "kms:Enable*",
        "kms:Get*",
        "kms:List*",
        "kms:Put*",
        "kms:Revoke*",
        "kms:ScheduleKeyDeletion",
        "kms:TagResource",
        "kms:UntagResource",
        "kms:Update*"
      ]
      resources = ["*"]

      principals {
        type        = "AWS"
        identifiers = var.key_admin_principal_arns
      }

      condition {
        test     = "StringEquals"
        variable = "kms:CallerAccount"
        values   = [local.account_id]
      }
    }
  }

  # The pipeline role gets only the data-plane actions that CodePipeline, CodeBuild,
  # and Amazon S3 need to encrypt and decrypt the pipeline artifacts.
  statement {
    sid    = "AllowPipelineRoleUseOfTheKey"
    effect = "Allow"
    actions = [
      "kms:Encrypt",
      "kms:Decrypt",
      "kms:ReEncrypt*",
      "kms:GenerateDataKey*",
      "kms:DescribeKey"
    ]
    resources = ["*"]

    principals {
      type        = "AWS"
      identifiers = [var.codepipeline_role_arn]
    }

    condition {
      test     = "StringEquals"
      variable = "kms:CallerAccount"
      values   = [local.account_id]
    }
  }
}
