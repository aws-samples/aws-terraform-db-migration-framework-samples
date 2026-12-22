# Requires TLS for all client connections
resource "aws_db_parameter_group" "default" {
  name   = "${var.identifier}-pg"
  family = var.family

  parameter {
    name  = "rds.force_ssl"
    value = "1"
  }
}
