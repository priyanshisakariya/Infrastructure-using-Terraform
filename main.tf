terraform {
  backend "s3" {
    bucket = "priyanshi-terraform-state-2026"
    key    = "dev/terraform.tfstate"
    region = "ap-south-1"
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }

  required_version = ">= 1.5.0"
}

provider "aws" {
  region = var.aws_region
}

# ============================================================
# VPC MODULE
# ============================================================

module "vpc" {
  source = "./modules/vpc"

  vpc_cidr                  = var.vpc_cidr
  public_subnet_cidr        = var.public_subnet_cidr
  private_subnet_cidr       = var.private_subnet_cidr
  availability_zone_public  = "ap-south-1a"
  availability_zone_private = "ap-south-1b"
  environment               = var.environment
}

# ============================================================
# IAM MODULE
# ============================================================

module "iam" {
  source = "./modules/iam"

  role_name = "${var.environment}-ec2-role"
}

# ============================================================
# SECURITY GROUP
# ============================================================

resource "aws_security_group" "web" {
  name        = "${var.environment}-web-sg"
  description = "Allow HTTP and SSH traffic"
  vpc_id      = module.vpc.vpc_id

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name        = "${var.environment}-web-sg"
    Environment = var.environment
    Project     = "aws-terraform-infrastructure"
  }
}

# ============================================================
# EC2 MODULE
# ============================================================

module "ec2" {
  source = "./modules/ec2"

  ami_id               = data.aws_ami.amazon_linux.id
  instance_type        = var.instance_type
  subnet_id            = module.vpc.public_subnet_id
  security_group_id    = aws_security_group.web.id
  iam_instance_profile = module.iam.instance_profile_name
  environment          = var.environment
}

# ============================================================
# S3 MODULE
# ============================================================

module "s3" {
  source = "./modules/s3"

  bucket_name = "priyanshi-terraform-state-2026"
  environment = var.environment
}

# ============================================================
# SAFE STATE MIGRATION
# ============================================================
# These blocks tell Terraform that the existing AWS resources
# have moved into modules. They are NOT new resources.
# Terraform should preserve the existing infrastructure.
# ============================================================

moved {
  from = aws_vpc.main
  to   = module.vpc.aws_vpc.main
}

moved {
  from = aws_internet_gateway.main
  to   = module.vpc.aws_internet_gateway.main
}

moved {
  from = aws_subnet.public
  to   = module.vpc.aws_subnet.public
}

moved {
  from = aws_subnet.private
  to   = module.vpc.aws_subnet.private
}

moved {
  from = aws_route_table.public
  to   = module.vpc.aws_route_table.public
}

moved {
  from = aws_route_table_association.public
  to   = module.vpc.aws_route_table_association.public
}

moved {
  from = aws_instance.web
  to   = module.ec2.aws_instance.web
}

moved {
  from = aws_iam_role.ec2_role
  to   = module.iam.aws_iam_role.ec2_role
}

moved {
  from = aws_iam_instance_profile.ec2_profile
  to   = module.iam.aws_iam_instance_profile.ec2_profile
}

moved {
  from = aws_iam_role_policy_attachment.s3_read_only
  to   = module.iam.aws_iam_role_policy_attachment.s3_read_only
}

moved {
  from = aws_s3_bucket.terraform_state
  to   = module.s3.aws_s3_bucket.terraform_state
}

moved {
  from = aws_s3_bucket_versioning.terraform_state
  to   = module.s3.aws_s3_bucket_versioning.terraform_state
}

moved {
  from = aws_s3_bucket_server_side_encryption_configuration.terraform_state
  to   = module.s3.aws_s3_bucket_server_side_encryption_configuration.terraform_state
}

moved {
  from = aws_s3_bucket_public_access_block.terraform_state
  to   = module.s3.aws_s3_bucket_public_access_block.terraform_state
}