
resource "aws_security_group" "report_exports" {
  name        = "report-exports"
  description = "Network access for the report exports service"
  vpc_id      = var.vpc_id

  ingress {
    description = "SSH for the on-call engineer"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "HTTPS out to AWS APIs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    service = "report-exports"
  }
}

resource "aws_network_interface" "report_exports" {
  subnet_id       = var.subnet_id
  security_groups = [aws_security_group.report_exports.id]

  tags = {
    service = "report-exports"
  }
}
