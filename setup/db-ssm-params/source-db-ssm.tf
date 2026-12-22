resource "aws_ssm_parameter" "source_read_replica" {
  name   = "${var.ssm_prefix}/source/read_replica"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_read_replica
}

resource "aws_ssm_parameter" "source_rds" {
  name   = "${var.ssm_prefix}/source/rds"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_rds
}

resource "aws_ssm_parameter" "source_use_cdc" {
  name   = "${var.ssm_prefix}/source/use_cdc"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_use_cdc
}

resource "aws_ssm_parameter" "source_extra_connection_attributes" {
  name   = "${var.ssm_prefix}/source/extra_connection_attributes"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_extra_connection_attributes
}

resource "aws_ssm_parameter" "source_db_engine" {
  name   = "${var.ssm_prefix}/source/db/engine"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_db_engine
}

resource "aws_ssm_parameter" "source_db_port" {
  name   = "${var.ssm_prefix}/source/db/port"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_db_port
}

resource "aws_ssm_parameter" "source_db_name" {
  name   = "${var.ssm_prefix}/source/db/name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_db_name
}

resource "aws_ssm_parameter" "source_db_host" {
  name   = "${var.ssm_prefix}/source/db/host"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_db_host
}

resource "aws_ssm_parameter" "source_db_version" {
  name   = "${var.ssm_prefix}/source/db/version"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_db_version
}

resource "aws_ssm_parameter" "source_db_secret_mgr_name" {
  name   = "${var.ssm_prefix}/source/db/secret_mgr_name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_db_secret_mgr_name
}

resource "aws_ssm_parameter" "source_db_dms_endpoint_prefix" {
  name   = "${var.ssm_prefix}/source/db/dms_endpoint_prefix"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_db_dms_endpoint_prefix
}

resource "aws_ssm_parameter" "source_create_src_dms_certificate" {
  name   = "${var.ssm_prefix}/source/create_src_dms_certificate"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_create_src_dms_certificate
}

resource "aws_ssm_parameter" "source_dms_certificate_name" {
  name   = "${var.ssm_prefix}/source/dms_certificate_name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_dms_certificate_name
}

resource "aws_ssm_parameter" "source_dms_certificate_arn" {
  name   = "${var.ssm_prefix}/source/dms_certificate_arn"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.source_dms_certificate_arn
}