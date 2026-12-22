resource "aws_ssm_parameter" "dms_subnet_id" {
  name   = "${var.ssm_prefix}/dms/subnet_id"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_subnet_id
}

resource "aws_ssm_parameter" "dms_subnet_group_id" {
  name   = "${var.ssm_prefix}/dms/subnet_group_id"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_subnet_group_id
}

resource "aws_ssm_parameter" "dms_ri_count" {
  name   = "${var.ssm_prefix}/dms/ri_count"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_count
}

resource "aws_ssm_parameter" "dms_ri_prefix" {
  name   = "${var.ssm_prefix}/dms/ri_prefix"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_prefix
}

resource "aws_ssm_parameter" "dms_ri_multi_az" {
  name   = "${var.ssm_prefix}/dms/ri_multi_az"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_multi_az
}

resource "aws_ssm_parameter" "dms_ri_public_access" {
  name   = "${var.ssm_prefix}/dms/ri_public_access"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_public_access
}

resource "aws_ssm_parameter" "dms_ri_az" {
  name   = "${var.ssm_prefix}/dms/ri_az"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_az
}

resource "aws_ssm_parameter" "dms_ri_instnace_class" {
  name   = "${var.ssm_prefix}/dms/ri_instnace_class"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_instnace_class
}

resource "aws_ssm_parameter" "dms_ri_engine_version" {
  name   = "${var.ssm_prefix}/dms/ri_engine_version"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_engine_version
}

resource "aws_ssm_parameter" "dms_ri_allocated_storage" {
  name   = "${var.ssm_prefix}/dms/ri_allocated_storage"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_allocated_storage
}

resource "aws_ssm_parameter" "dms_ri_sg_ids" {
  name   = "${var.ssm_prefix}/dms/ri_sg_ids"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_sg_ids
}

resource "aws_ssm_parameter" "dms_ri_sns_topic" {
  name   = "${var.ssm_prefix}/dms/ri_sns_topic"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_sns_topic
}

resource "aws_ssm_parameter" "dms_ri_cw_logs_retention" {
  name   = "${var.ssm_prefix}/dms/ri_cw_logs_retention"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_cw_logs_retention
}

resource "aws_ssm_parameter" "dms_ri_maint_window" {
  name   = "${var.ssm_prefix}/dms/ri_maint_window"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_ri_maint_window
}

resource "aws_ssm_parameter" "dms_cw_custom_namespace" {
  name   = "${var.ssm_prefix}/dms/cw_custom_namespace"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_cw_custom_namespace
}

resource "aws_ssm_parameter" "dms_create_subnet_group" {
  name   = "${var.ssm_prefix}/dms/create_subnet_group"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_create_subnet_group
}

resource "aws_ssm_parameter" "dms_create_default_roles" {
  name   = "${var.ssm_prefix}/dms/create_default_roles"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.dms_create_default_roles
}