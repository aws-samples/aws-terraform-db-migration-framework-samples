resource "aws_ssm_parameter" "target_identifier" {
  name   = "${var.ssm_prefix}/target/identifier"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_identifier
}

resource "aws_ssm_parameter" "target_sg_ports" {
  name   = "${var.ssm_prefix}/target/db/sg_ports"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_sg_ports
}

resource "aws_ssm_parameter" "target_from_db_port" {
  name   = "${var.ssm_prefix}/target/from_db_port"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_from_db_port
}

resource "aws_ssm_parameter" "target_to_db_port" {
  name   = "${var.ssm_prefix}/target/to_db_port"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_to_db_port
}

resource "aws_ssm_parameter" "target_project_name" {
  name   = "${var.ssm_prefix}/target/project_name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_project_name
}

resource "aws_ssm_parameter" "target_repo_name" {
  name   = "${var.ssm_prefix}/target/repo_name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_repo_name
}

resource "aws_ssm_parameter" "target_repo_branch" {
  name   = "${var.ssm_prefix}/target/repo_branch"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_repo_branch
}

resource "aws_ssm_parameter" "target_db_name" {
  name   = "${var.ssm_prefix}/target/db/name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_name
}

resource "aws_ssm_parameter" "target_db_parameter_group_name" {
  name   = "${var.ssm_prefix}/target/db/parameter_group_name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_parameter_group_name
}

resource "aws_ssm_parameter" "target_infra_subnet_ids" {
  name   = "${var.ssm_prefix}/target/infra/subnet_ids"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_infra_subnet_ids
}

resource "aws_ssm_parameter" "target_infra_aws_region" {
  name   = "${var.ssm_prefix}/target/infra/aws_region"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_infra_aws_region
}

resource "aws_ssm_parameter" "target_infra_aws_account_id" {
  name   = "${var.ssm_prefix}/target/infra/aws_account_id"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_infra_aws_account_id
}

resource "aws_ssm_parameter" "target_db_port" {
  name   = "${var.ssm_prefix}/target/db/port"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_port
}

resource "aws_ssm_parameter" "target_db_dbname" {
  name   = "${var.ssm_prefix}/target/db/dbname"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_dbname
}

resource "aws_ssm_parameter" "target_db_allocated_storage" {
  name   = "${var.ssm_prefix}/target/db/allocated_storage"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_allocated_storage
}

resource "aws_ssm_parameter" "target_db_max_allocated_storage" {
  name   = "${var.ssm_prefix}/target/db/max_allocated_storage"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_max_allocated_storage
}

resource "aws_ssm_parameter" "target_db_engine" {
  name   = "${var.ssm_prefix}/target/db/engine"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_engine
}

resource "aws_ssm_parameter" "target_db_engine_version" {
  name   = "${var.ssm_prefix}/target/db/engine_version"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_engine_version
}

resource "aws_ssm_parameter" "target_db_instace_class" {
  name   = "${var.ssm_prefix}/target/db/instace_class"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_instace_class
}

resource "aws_ssm_parameter" "target_db_transit" {
  name   = "${var.ssm_prefix}/target/db/transit"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_transit
}

resource "aws_ssm_parameter" "target_db_family" {
  name   = "${var.ssm_prefix}/target/db/family"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_family
}

resource "aws_ssm_parameter" "target_db_backup_retention_period" {
  name   = "${var.ssm_prefix}/target/db/backup_retention_period"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_backup_retention_period
}

resource "aws_ssm_parameter" "target_infra_vpc_id" {
  name   = "${var.ssm_prefix}/target/infra/vpc_id"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_infra_vpc_id
}

resource "aws_ssm_parameter" "target_infra_cidr_blocks" {
  name   = "${var.ssm_prefix}/target/infra/cidr_blocks"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_infra_cidr_blocks
}

resource "aws_ssm_parameter" "target_infra_sg_id" {
  name   = "${var.ssm_prefix}/target/infra/sg_id"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_infra_sg_id
}

resource "aws_ssm_parameter" "target_db_secret_mgr_name" {
  name   = "${var.ssm_prefix}/target/db/secret_mgr_name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_secret_mgr_name
}

resource "aws_ssm_parameter" "target_db_ssl_mode" {
  name   = "${var.ssm_prefix}/target/db/ssl_mode"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_ssl_mode
}

resource "aws_ssm_parameter" "target_db_extra_connection_attributes" {
  name   = "${var.ssm_prefix}/target/db/extra_connection_attributes"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_extra_connection_attributes
}

resource "aws_ssm_parameter" "target_db_dms_endpoint_prefix" {
  name   = "${var.ssm_prefix}/target/db/dms_endpoint_prefix"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_dms_endpoint_prefix
}

resource "aws_ssm_parameter" "target_db_create_tgt_dms_certificate" {
  name   = "${var.ssm_prefix}/target/db/create_tgt_dms_certificate"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_create_tgt_dms_certificate
}

resource "aws_ssm_parameter" "target_db_dms_certificate_name" {
  name   = "${var.ssm_prefix}/target/db/dms_certificate_name"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_dms_certificate_name
}

resource "aws_ssm_parameter" "target_db_tgt_dms_certificate_arn" {
  name   = "${var.ssm_prefix}/target/db/dms_certificate_arn"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_dms_certificate_arn
}

resource "aws_ssm_parameter" "target_client" {
  name   = "${var.ssm_prefix}/target/client"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_client
}

resource "aws_ssm_parameter" "target_db_multi_az" {
  name   = "${var.ssm_prefix}/target/db/multi_az"
  type   = "SecureString"
  key_id = aws_kms_key.this.arn
  value  = var.target_db_multi_az
}
