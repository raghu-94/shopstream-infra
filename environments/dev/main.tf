terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Remote state — store in S3, lock with DynamoDB
  # Replace YOUR_ACCOUNT_ID before running
  backend "s3" {
    bucket         = "shopstream-tfstate-YOUR_ACCOUNT_ID"
    key            = "dev/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "shopstream-tf-locks"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
  default_tags {
    tags = {
      Project     = "shopstream"
      Environment = var.environment
      ManagedBy   = "terraform"
    }
  }
}

# ── VPC ──────────────────────────────────────────
module "vpc" {
  source      = "../../modules/vpc"
  environment = var.environment
  cidr_block  = var.vpc_cidr
  azs         = var.availability_zones
}

# ── EKS ──────────────────────────────────────────
module "eks" {
  source             = "../../modules/eks"
  environment        = var.environment
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids
  kubernetes_version = var.kubernetes_version
  instance_type      = var.eks_instance_type
  desired_nodes      = var.eks_desired_nodes
  min_nodes          = var.eks_min_nodes
  max_nodes          = var.eks_max_nodes
}

# ── RDS ──────────────────────────────────────────
# Fetch DB password from Secrets Manager (never hardcode)
data "aws_secretsmanager_secret_version" "db_password" {
  secret_id = "shopstream/${var.environment}/db-password"
}

module "rds" {
  source           = "../../modules/rds"
  environment      = var.environment
  vpc_id           = module.vpc.vpc_id
  subnet_ids       = module.vpc.private_subnet_ids
  master_username  = "shopstream_admin"
  master_password  = data.aws_secretsmanager_secret_version.db_password.secret_string
  instance_class   = var.rds_instance_class
  instance_count   = var.rds_instance_count
}

# ── ECR Repositories ─────────────────────────────
resource "aws_ecr_repository" "auth_service" {
  name                 = "${var.environment}/auth-service"
  image_tag_mutability = "IMMUTABLE"    # prevent overwriting tags — git SHA tags are permanent

  image_scanning_configuration {
    scan_on_push = true
  }
}

resource "aws_ecr_repository" "payment_service" {
  name                 = "${var.environment}/payment-service"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }
}
