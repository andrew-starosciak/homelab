terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Uncomment after creating the S3 bucket:
  # backend "s3" {
  #   bucket = "nanoclaw-terraform-state"
  #   key    = "engine/terraform.tfstate"
  #   region = "us-east-1"
  # }
}

provider "aws" {
  region = var.aws_region
}

# --- VPC (use default) ---

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
  filter {
    name   = "default-for-az"
    values = ["true"]
  }
}

# --- Security Group ---

resource "aws_security_group" "nanoclaw" {
  name        = "nanoclaw-${var.environment}"
  description = "NanoClaw instance security group"
  vpc_id      = data.aws_vpc.default.id

  # SSH
  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  # Tailscale WireGuard
  ingress {
    description = "Tailscale UDP"
    from_port   = 41641
    to_port     = 41641
    protocol    = "udp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # All outbound
  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "nanoclaw-sg"
    Environment = var.environment
  }
}

# --- EC2 Instance ---

resource "aws_instance" "nanoclaw" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.nanoclaw.id]
  subnet_id              = data.aws_subnets.default.ids[0]

  root_block_device {
    volume_size = 30
    volume_type = "gp3"
  }

  tags = {
    Name        = "nanoclaw-${var.environment}"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# --- Elastic IP ---

resource "aws_eip" "nanoclaw" {
  instance = aws_instance.nanoclaw.id
  domain   = "vpc"

  tags = {
    Name        = "nanoclaw-eip"
    Environment = var.environment
  }
}
