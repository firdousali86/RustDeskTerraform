provider "aws" {
  region = var.aws_region
}

# Fetch the latest Ubuntu 24.04 AMI
data "aws_ami" "ubuntu" {
  most_recent = true
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
  owners = ["099720109477"] # Canonical
}

# Default VPC ID
data "aws_vpc" "default" {
  default = true
}

# Security group for RustDesk
resource "aws_security_group" "rustdesk_sg" {
  name        = "rustdesk-sg"
  description = "Security group for RustDesk server"
  vpc_id      = data.aws_vpc.default.id

  # SSH Access
  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # RustDesk TCP ports
  ingress {
    from_port   = 21115
    to_port     = 21119
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # RustDesk UDP port 21116
  ingress {
    from_port   = 21116
    to_port     = 21116
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1" # all protocols
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "RustDesk-SG"
  }
}

resource "aws_instance" "rustdesk_server" {
  ami           = data.aws_ami.ubuntu.id
  instance_type = var.instance_type
  key_name      = var.key_name

  vpc_security_group_ids = [aws_security_group.rustdesk_sg.id]

  # Provisioning script
  user_data = file("${path.module}/user_data.sh")

  tags = {
    Name = "RustDesk-Server"
  }

  # Ensure user_data changes recreate the instance if necessary, or use lifecycle
  lifecycle {
    create_before_destroy = true
  }
}
