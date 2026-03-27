terraform {
  required_version = ">= 1.7"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    bucket         = "REPLACE_ACCOUNT_ID-prod-terraform-state"
    key            = "prod/terraform.tfstate"
    region         = "ap-south-1"
    dynamodb_table = "prod-terraform-state-lock"
    encrypt        = true
  }
}

provider "aws" {
  region = var.aws_region
  default_tags { tags = { Project = "shopstream", Environment = "prod", ManagedBy = "terraform" } }
}

module "vpc" {
  source      = "../../modules/vpc"
  environment = "prod"
  cidr_block  = var.vpc_cidr
  azs         = var.availability_zones
}

module "eks" {
  source             = "../../modules/eks"
  environment        = "prod"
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
  environment          = "prod"
  vpc_id               = module.vpc.vpc_id
  subnet_ids           = module.vpc.private_subnet_ids
  allowed_cidr_blocks  = module.vpc.private_subnet_cidrs
  instance_class       = var.rds_instance_class
  engine_version       = var.rds_engine_version
}

module "iam" {
  source                = "../../modules/iam"
  environment           = "prod"
  aws_account_id        = var.aws_account_id
  github_org            = var.github_org
  github_repo           = var.github_repo
  eks_oidc_provider_arn = module.eks.oidc_provider_arn
  eks_oidc_issuer       = module.eks.oidc_issuer
}

# ── Outputs consumed by CI/CD pipeline (Project 01) ──────────────
output "eks_cluster_name"       { value = module.eks.cluster_name }
output "eks_cluster_arn"        { value = module.eks.cluster_arn }
output "ecr_repository_url"     { value = module.eks.ecr_repository_url }
output "rds_endpoint"           { value = module.rds.cluster_endpoint }
output "rds_secret_arn"         { value = module.rds.master_user_secret_arn }
output "vpc_id"                 { value = module.vpc.vpc_id }
output "private_subnet_ids"     { value = module.vpc.private_subnet_ids }
output "github_actions_role_arn" { value = module.iam.github_actions_role_arn }
