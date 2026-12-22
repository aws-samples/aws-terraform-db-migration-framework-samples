# Customer managed key created by setup/db-ssm-params. It encrypts the DB storage,
# the Performance Insights data, the master user secret, and the output parameters.
data "aws_kms_key" "cmk" {
  key_id = "alias/${var.kms_key_alias}"
}

data "aws_iam_role" "rds_monitoring" {
  name = var.monitoring_role_name
}

# Multi-AZ is set by var.multi_az (default true). The Semgrep rule matches only the literal value "multi_az = true".
resource "aws_db_instance" "default" { # nosemgrep: terraform.aws.best-practice.aws-rds-multiaz-not-enabled.aws-rds-multiaz-not-enabled
  allocated_storage       = var.allocated_storage
  max_allocated_storage   = var.max_allocated_storage
  engine                  = var.engine
  engine_version          = var.engine_version
  instance_class          = var.instance_class
  identifier              = var.identifier
  backup_retention_period = var.backup_retention_period
  db_subnet_group_name    = aws_db_subnet_group.subnet_group.name
  parameter_group_name    = aws_db_parameter_group.default.name
  db_name                 = var.db_name
  port                    = var.port
  vpc_security_group_ids  = [aws_security_group.test-rds.id]
  publicly_accessible     = false
  multi_az                = var.multi_az

  # Encryption at rest with the customer managed key
  storage_encrypted = true
  kms_key_id        = data.aws_kms_key.cmk.arn

  # RDS generates the master password and stores it in Secrets Manager. No password is in the code, variables, or state.
  username                      = var.master_username
  manage_master_user_password   = true
  master_user_secret_kms_key_id = data.aws_kms_key.cmk.arn

  # IAM database authentication
  iam_database_authentication_enabled = true

  # Database Insights (Standard mode) with Performance Insights, encrypted with the customer managed key.
  # The 7-day retention is included at no additional cost.
  database_insights_mode                = "standard"
  performance_insights_enabled          = true
  performance_insights_kms_key_id       = data.aws_kms_key.cmk.arn
  performance_insights_retention_period = 7

  # Enhanced Monitoring. The monitoring role is created by setup/db-ssm-params, so the pipeline doesn't create IAM roles.
  monitoring_interval = var.monitoring_interval
  monitoring_role_arn = data.aws_iam_role.rds_monitoring.arn

  enabled_cloudwatch_logs_exports = ["postgresql", "upgrade"]
  auto_minor_version_upgrade      = true
  copy_tags_to_snapshot           = true
  deletion_protection             = var.deletion_protection
  skip_final_snapshot             = var.skip_final_snapshot
  final_snapshot_identifier       = var.skip_final_snapshot ? null : "${var.identifier}-final"

  tags = merge(
    local.common_tags,
    {
      Name = var.client
    }
  )
}

resource "aws_db_subnet_group" "subnet_group" {
  name       = "${var.identifier}-subnet-group"
  subnet_ids = var.subnet_ids
  tags = merge(
    local.common_tags,
    {
      Name = var.client
    }
  )
}
