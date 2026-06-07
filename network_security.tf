# -------------------------
# Variables (already defined in variables.tf)
# -------------------------

# -------------------------
# Get ENIs of existing instances (CORRECT WAY)
# -------------------------
data "aws_network_interface" "public_eni" {
  filter {
    name   = "attachment.instance-id"
    values = [var.public_instance_id]
  }
}

data "aws_network_interface" "private_eni" {
  filter {
    name   = "attachment.instance-id"
    values = [var.private_instance_id]
  }
}

# -------------------------
# SSH Security Group
# -------------------------
resource "aws_security_group" "ssh_sg" {
  name   = "cmtr-xpj56jfp-ssh-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip_range
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = var.allowed_ip_range
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = "cmtr-xpj56jfp"
  }
}

# -------------------------
# Public HTTP Security Group
# -------------------------
resource "aws_security_group" "public_http_sg" {
  name   = "cmtr-xpj56jfp-public-http-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = var.allowed_ip_range
  }

  ingress {
    from_port   = -1
    to_port     = -1
    protocol    = "icmp"
    cidr_blocks = var.allowed_ip_range
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = "cmtr-xpj56jfp"
  }
}

# -------------------------
# Private HTTP Security Group
# -------------------------
resource "aws_security_group" "private_http_sg" {
  name   = "cmtr-xpj56jfp-private-http-sg"
  vpc_id = var.vpc_id

  ingress {
    from_port       = 8080
    to_port         = 8080
    protocol        = "tcp"
    security_groups = [aws_security_group.public_http_sg.id]
  }

  ingress {
    from_port       = -1
    to_port         = -1
    protocol        = "icmp"
    security_groups = [aws_security_group.public_http_sg.id]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Project = "cmtr-xpj56jfp"
  }
}

# -------------------------
# Attach SGs to PUBLIC instance ENI
# -------------------------
resource "aws_network_interface_sg_attachment" "public_ssh" {
  security_group_id    = aws_security_group.ssh_sg.id
  network_interface_id = data.aws_network_interface.public_eni.id
}

resource "aws_network_interface_sg_attachment" "public_http" {
  security_group_id    = aws_security_group.public_http_sg.id
  network_interface_id = data.aws_network_interface.public_eni.id
}

# -------------------------
# Attach SGs to PRIVATE instance ENI
# -------------------------
resource "aws_network_interface_sg_attachment" "private_ssh" {
  security_group_id    = aws_security_group.ssh_sg.id
  network_interface_id = data.aws_network_interface.private_eni.id
}

resource "aws_network_interface_sg_attachment" "private_http" {
  security_group_id    = aws_security_group.private_http_sg.id
  network_interface_id = data.aws_network_interface.private_eni.id
}