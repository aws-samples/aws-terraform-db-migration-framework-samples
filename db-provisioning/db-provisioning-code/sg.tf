resource "aws_security_group" "test-rds" {
  name        = "${var.identifier}-sg"
  description = "Allows database client access to the target RDS DB instance"
  vpc_id      = var.vpc_id

  dynamic "ingress" {
    for_each = var.sg_ports
    iterator = port
    content {
      description = "Database access on port ${port.value} from the allowed CIDR blocks"
      from_port   = port.value
      to_port     = port.value
      protocol    = var.protocol
      cidr_blocks = var.cidr_blocks
    }
  }
}
