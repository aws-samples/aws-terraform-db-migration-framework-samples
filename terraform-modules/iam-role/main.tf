locals {
  partition  = data.aws_partition.current.partition
  region     = data.aws_region.current.region
  account_id = data.aws_caller_identity.current.account_id

  kms_key_arns   = concat([var.kms_key_arn], var.additional_kms_key_arns)
  s3_bucket_arns = concat([var.s3_bucket_arn], var.additional_s3_bucket_arns)

  # Secrets Manager adds a six-character suffix to secret ARNs. A name that ends with "*" is used as a prefix.
  secret_arns = [
    for name in var.secretsmanager_secret_names :
    endswith(name, "*") ? "arn:${local.partition}:secretsmanager:${local.region}:${local.account_id}:secret:${name}" : "arn:${local.partition}:secretsmanager:${local.region}:${local.account_id}:secret:${name}-??????"
  ]

  rds_enabled          = var.rds_db_identifier != ""
  rds_subnet_group     = "${var.rds_db_identifier}-subnet-group"
  rds_parameter_group  = "${var.rds_db_identifier}-pg"
  vpc_arn              = var.vpc_id != "" ? "arn:${local.partition}:ec2:${local.region}:${local.account_id}:vpc/${var.vpc_id}" : "arn:${local.partition}:ec2:${local.region}:${local.account_id}:vpc/*"
  needs_service_grants = local.rds_enabled || var.enable_dms
}

resource "aws_iam_role" "codepipeline_role" {
  count              = var.create_new_role ? 1 : 0
  name               = "${var.codepipeline_iam_role_name}-${local.region}"
  tags               = var.tags
  assume_role_policy = data.aws_iam_policy_document.assume_role.json
  path               = "/"
}

data "aws_iam_policy_document" "assume_role" {
  statement {
    effect  = "Allow"
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["codepipeline.amazonaws.com", "codebuild.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [local.account_id]
    }
  }
}

data "aws_iam_policy_document" "codepipeline_policy" {
  # Pipeline artifact bucket (and optional extra buckets, for example a Terraform state bucket).
  statement {
    sid    = "ArtifactBucketAccess"
    effect = "Allow"
    actions = [
      "s3:GetBucketAcl",
      "s3:GetBucketLocation",
      "s3:GetBucketVersioning",
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:ListBucket",
      "s3:PutObject",
      "s3:PutObjectAcl"
    ]
    resources = concat(local.s3_bucket_arns, [for arn in local.s3_bucket_arns : "${arn}/*"])
  }

  # Data-plane use of the pipeline KMS key and of the keys passed in additional_kms_key_arns.
  statement {
    sid    = "UseProjectKmsKeys"
    effect = "Allow"
    actions = [
      "kms:Decrypt",
      "kms:DescribeKey",
      "kms:Encrypt",
      "kms:GenerateDataKey*",
      "kms:ReEncrypt*"
    ]
    resources = local.kms_key_arns
  }

  # Amazon RDS and AWS DMS create grants on the customer managed key for the resources they manage.
  dynamic "statement" {
    for_each = local.needs_service_grants ? [1] : []
    content {
      sid       = "AllowKmsGrantsForAwsResources"
      effect    = "Allow"
      actions   = ["kms:CreateGrant"]
      resources = local.kms_key_arns

      condition {
        test     = "Bool"
        variable = "kms:GrantIsForAWSResource"
        values   = ["true"]
      }
    }
  }

  # Read-only access to the source repository (CodePipeline source action).
  statement {
    sid    = "CodeCommitSourceRead"
    effect = "Allow"
    actions = [
      "codecommit:CancelUploadArchive",
      "codecommit:GetBranch",
      "codecommit:GetCommit",
      "codecommit:GetRepository",
      "codecommit:GetUploadArchiveStatus",
      "codecommit:GitPull",
      "codecommit:UploadArchive"
    ]
    resources = ["arn:${local.partition}:codecommit:${local.region}:${local.account_id}:${var.source_repository_name}"]
  }

  statement {
    sid    = "RunProjectBuilds"
    effect = "Allow"
    actions = [
      "codebuild:BatchGetBuilds",
      "codebuild:BatchGetProjects",
      "codebuild:StartBuild"
    ]
    resources = ["arn:${local.partition}:codebuild:${local.region}:${local.account_id}:project/${var.project_name}-*"]
  }

  statement {
    sid    = "WriteProjectBuildReports"
    effect = "Allow"
    actions = [
      "codebuild:BatchPutTestCases",
      "codebuild:CreateReport",
      "codebuild:CreateReportGroup",
      "codebuild:UpdateReport"
    ]
    resources = ["arn:${local.partition}:codebuild:${local.region}:${local.account_id}:report-group/${var.project_name}-*"]
  }

  statement {
    sid    = "WriteProjectBuildLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      "arn:${local.partition}:logs:${local.region}:${local.account_id}:log-group:/aws/codebuild/${var.project_name}-*",
      "arn:${local.partition}:logs:${local.region}:${local.account_id}:log-group:/aws/codebuild/${var.project_name}-*:log-stream:*"
    ]
  }

  # Read the project configuration from Parameter Store (buildspec parameter-store and validation scripts).
  statement {
    sid    = "ReadProjectParameters"
    effect = "Allow"
    actions = [
      "ssm:GetParameter",
      "ssm:GetParameters",
      "ssm:GetParametersByPath"
    ]
    resources = ["arn:${local.partition}:ssm:${local.region}:${local.account_id}:parameter${var.ssm_parameter_path}/*"]
  }

  # Parameters that the pipeline itself creates (for example, the target database endpoint).
  dynamic "statement" {
    for_each = length(var.ssm_writable_parameter_names) > 0 ? [1] : []
    content {
      sid    = "WriteProjectOutputParameters"
      effect = "Allow"
      actions = [
        "ssm:AddTagsToResource",
        "ssm:DeleteParameter",
        "ssm:ListTagsForResource",
        "ssm:PutParameter"
      ]
      resources = [for name in var.ssm_writable_parameter_names : "arn:${local.partition}:ssm:${local.region}:${local.account_id}:parameter${name}"]
    }
  }

  # Actions that don't support resource-level permissions. They are read-only.
  statement {
    sid    = "ReadOnlyActionsWithoutResourceLevelPermissions"
    effect = "Allow"
    actions = concat(
      [
        "ec2:DescribeSecurityGroupRules",
        "ec2:DescribeSecurityGroups",
        "ec2:DescribeSubnets",
        "ec2:DescribeVpcs",
        "kms:ListAliases",
        "ssm:DescribeParameters"
      ],
      local.rds_enabled ? ["ec2:DescribeNetworkInterfaces", "rds:DescribeDBEngineVersions"] : [],
      var.enable_dms ? [
        "dms:DescribeAccountAttributes",
        "dms:DescribeCertificates",
        "dms:DescribeEndpoints",
        "dms:DescribeReplicationInstances",
        "dms:DescribeReplicationSubnetGroups"
      ] : []
    )
    resources = ["*"]
  }

  dynamic "statement" {
    for_each = length(local.secret_arns) > 0 ? [1] : []
    content {
      sid       = "ReadDatabaseSecrets"
      effect    = "Allow"
      actions   = ["secretsmanager:DescribeSecret", "secretsmanager:GetSecretValue"]
      resources = local.secret_arns
    }
  }

  # Integration pipeline: start and monitor only the child pipelines.
  dynamic "statement" {
    for_each = length(var.child_pipeline_names) > 0 ? [1] : []
    content {
      sid    = "RunChildPipelines"
      effect = "Allow"
      actions = [
        "codepipeline:GetPipeline",
        "codepipeline:GetPipelineExecution",
        "codepipeline:GetPipelineState",
        "codepipeline:ListPipelineExecutions",
        "codepipeline:StartPipelineExecution"
      ]
      resources = [for name in var.child_pipeline_names : "arn:${local.partition}:codepipeline:${local.region}:${local.account_id}:${name}"]
    }
  }

  # Provisioning pipeline: only the target DB instance, its subnet group, and its parameter group.
  dynamic "statement" {
    for_each = local.rds_enabled ? [1] : []
    content {
      sid    = "ManageTargetDatabase"
      effect = "Allow"
      actions = [
        "rds:AddTagsToResource",
        "rds:CreateDBInstance",
        "rds:CreateDBParameterGroup",
        "rds:CreateDBSubnetGroup",
        "rds:DeleteDBInstance",
        "rds:DeleteDBParameterGroup",
        "rds:DeleteDBSubnetGroup",
        "rds:DescribeDBInstances",
        "rds:DescribeDBParameterGroups",
        "rds:DescribeDBParameters",
        "rds:DescribeDBSubnetGroups",
        "rds:ListTagsForResource",
        "rds:ModifyDBInstance",
        "rds:ModifyDBParameterGroup",
        "rds:ModifyDBSubnetGroup",
        "rds:RebootDBInstance",
        "rds:RemoveTagsFromResource"
      ]
      resources = [
        "arn:${local.partition}:rds:${local.region}:${local.account_id}:db:${var.rds_db_identifier}",
        "arn:${local.partition}:rds:${local.region}:${local.account_id}:subgrp:${local.rds_subnet_group}",
        "arn:${local.partition}:rds:${local.region}:${local.account_id}:pg:${local.rds_parameter_group}",
        "arn:${local.partition}:rds:${local.region}:${local.account_id}:og:default:*"
      ]
    }
  }

  # RDS manages the master user password in Secrets Manager (secret names start with rds!db-).
  dynamic "statement" {
    for_each = local.rds_enabled ? [1] : []
    content {
      sid       = "CreateRdsManagedMasterSecret"
      effect    = "Allow"
      actions   = ["secretsmanager:CreateSecret", "secretsmanager:TagResource"]
      resources = ["arn:${local.partition}:secretsmanager:${local.region}:${local.account_id}:secret:rds!db-*"]
    }
  }

  # Pass only the Enhanced Monitoring role (created by setup/db-ssm-params) to RDS.
  dynamic "statement" {
    for_each = local.rds_enabled ? [1] : []
    content {
      sid       = "PassRdsMonitoringRole"
      effect    = "Allow"
      actions   = ["iam:PassRole"]
      resources = ["arn:${local.partition}:iam::${local.account_id}:role/${var.rds_monitoring_role_name}"]

      condition {
        test     = "StringEquals"
        variable = "iam:PassedToService"
        values   = ["monitoring.rds.amazonaws.com"]
      }
    }
  }

  dynamic "statement" {
    for_each = local.rds_enabled ? [1] : []
    content {
      sid       = "ReadRdsMonitoringRole"
      effect    = "Allow"
      actions   = ["iam:GetRole"]
      resources = ["arn:${local.partition}:iam::${local.account_id}:role/${var.rds_monitoring_role_name}"]
    }
  }

  # Security group of the target DB instance, in the target VPC only.
  dynamic "statement" {
    for_each = local.rds_enabled ? [1] : []
    content {
      sid     = "CreateTargetDatabaseSecurityGroup"
      effect  = "Allow"
      actions = ["ec2:CreateSecurityGroup"]
      resources = [
        local.vpc_arn,
        "arn:${local.partition}:ec2:${local.region}:${local.account_id}:security-group/*"
      ]
    }
  }

  # Tags can be added only while the security group is created.
  dynamic "statement" {
    for_each = local.rds_enabled ? [1] : []
    content {
      sid       = "TagNewSecurityGroup"
      effect    = "Allow"
      actions   = ["ec2:CreateTags"]
      resources = ["arn:${local.partition}:ec2:${local.region}:${local.account_id}:security-group/*"]

      condition {
        test     = "StringEquals"
        variable = "ec2:CreateAction"
        values   = ["CreateSecurityGroup"]
      }
    }
  }

  dynamic "statement" {
    for_each = local.rds_enabled ? [1] : []
    content {
      sid    = "ManageTargetDatabaseSecurityGroupRules"
      effect = "Allow"
      actions = [
        "ec2:AuthorizeSecurityGroupEgress",
        "ec2:AuthorizeSecurityGroupIngress",
        "ec2:DeleteSecurityGroup",
        "ec2:RevokeSecurityGroupEgress",
        "ec2:RevokeSecurityGroupIngress"
      ]
      resources = ["arn:${local.partition}:ec2:${local.region}:${local.account_id}:security-group/*"]

      condition {
        test     = "ArnLike"
        variable = "ec2:Vpc"
        values   = [local.vpc_arn]
      }
    }
  }

  # DMS pipeline: replication instances, endpoints, and certificates have generated ARNs, so they are
  # scoped to the resource type in this account and Region. The subnet group is scoped by name.
  dynamic "statement" {
    for_each = var.enable_dms ? [1] : []
    content {
      sid    = "ManageDmsResources"
      effect = "Allow"
      actions = [
        "dms:AddTagsToResource",
        "dms:CreateEndpoint",
        "dms:CreateReplicationInstance",
        "dms:CreateReplicationSubnetGroup",
        "dms:DeleteCertificate",
        "dms:DeleteEndpoint",
        "dms:DeleteReplicationInstance",
        "dms:DeleteReplicationSubnetGroup",
        "dms:ImportCertificate",
        "dms:ListTagsForResource",
        "dms:ModifyEndpoint",
        "dms:ModifyReplicationInstance",
        "dms:ModifyReplicationSubnetGroup",
        "dms:RemoveTagsFromResource"
      ]
      resources = [
        "arn:${local.partition}:dms:${local.region}:${local.account_id}:rep:*",
        "arn:${local.partition}:dms:${local.region}:${local.account_id}:endpoint:*",
        "arn:${local.partition}:dms:${local.region}:${local.account_id}:cert:*",
        "arn:${local.partition}:dms:${local.region}:${local.account_id}:subgrp:${var.dms_subnet_group_name}"
      ]
    }
  }

  # AWS DMS uses the dms-vpc-role service role for replication subnet groups.
  dynamic "statement" {
    for_each = var.enable_dms ? [1] : []
    content {
      sid       = "PassDmsVpcRole"
      effect    = "Allow"
      actions   = ["iam:PassRole"]
      resources = ["arn:${local.partition}:iam::${local.account_id}:role/dms-vpc-role"]

      condition {
        test     = "StringEquals"
        variable = "iam:PassedToService"
        values   = ["dms.amazonaws.com"]
      }
    }
  }
}

resource "aws_iam_policy" "codepipeline_policy" {
  count       = var.create_new_role ? 1 : 0
  name        = "${var.project_name}-codepipeline-policy-${local.region}"
  description = "Least-privilege policy for the ${var.project_name} pipeline and its CodeBuild projects"
  tags        = var.tags
  policy      = data.aws_iam_policy_document.codepipeline_policy.json
}

resource "aws_iam_role_policy_attachment" "codepipeline_role_attach" {
  count      = var.create_new_role ? 1 : 0
  role       = aws_iam_role.codepipeline_role[0].name
  policy_arn = aws_iam_policy.codepipeline_policy[0].arn
}
