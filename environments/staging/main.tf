terraform {
  required_version = ">= 1.7"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    bucket         = "REPLACE_ACCOUNT_ID-staging-terraform-state"
    key            = "staging/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "staging-terraform-state-lock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
  default_tags { tags = { Project = "shopstream", Environment = "staging", ManagedBy = "terraform" } }
}

module "vpc" {
  source      = "../../modules/vpc"
  environment = "staging"
  cidr_block  = var.vpc_cidr
  azs         = var.availability_zones
}

module "eks" {
  source             = "../../modules/eks"
  environment        = "staging"
  vpc_id             = module.vpc.vpc_id
  subnet_ids         = module.vpc.private_subnet_ids
  kubernetes_version = var.kubernetes_version
  instance_type      = var.eks_instance_type
  desired_nodes      = var.eks_desired_nodes
  min_nodes          = var.eks_min_nodes
  max_nodes          = var.eks_max_nodes
}

module "rds" {
  source               = "../../modules/rds"
  environment          = "staging"
  vpc_id               = module.vpc.vpc_id
  subnet_ids           = module.vpc.private_subnet_ids
  allowed_cidr_blocks  = module.vpc.private_subnet_cidrs
  instance_class       = var.rds_instance_class
  engine_version       = var.rds_engine_version
}

module "iam" {
  source               = "../../modules/iam"
  environment          = "staging"
  aws_account_id       = var.aws_account_id
  github_org           = var.github_org
  github_repo          = var.github_repo
  eks_oidc_provider_arn = module.eks.oidc_provider_arn
  eks_oidc_issuer      = module.eks.oidc_issuer
}
