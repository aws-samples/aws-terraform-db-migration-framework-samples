resource "aws_ssm_parameter" "db" {
  name   = "${var.ssm_prefix}/target/db/ssm/host"
  type   = "SecureString"
  key_id = data.aws_kms_key.cmk.arn
  value  = aws_db_instance.default.address
}

# ARN of the RDS managed master user secret. The DMS pipeline reads it for the target endpoint.
resource "aws_ssm_parameter" "db_master_secret_arn" {
  name   = "${var.ssm_prefix}/target/db/ssm/master_secret_arn"
  type   = "SecureString"
  key_id = data.aws_kms_key.cmk.arn
  value  = aws_db_instance.default.master_user_secret[0].secret_arn
}
