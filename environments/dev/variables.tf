variable "aws_region"         { type = string }
variable "environment"        { type = string }
variable "vpc_cidr"           { type = string }
variable "availability_zones" { type = list(string) }
variable "kubernetes_version" { type = string; default = "1.29" }
variable "eks_instance_type"  { type = string }
variable "eks_desired_nodes"  { type = number }
variable "eks_min_nodes"      { type = number }
variable "eks_max_nodes"      { type = number }
variable "rds_instance_class" { type = string }
variable "rds_instance_count" { type = number; default = 1 }

output "eks_cluster_name" {
  description = "EKS cluster name — used by CI/CD to configure kubectl"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS API endpoint"
  value       = module.eks.cluster_endpoint
}

output "auth_service_ecr_url" {
  description = "ECR URL for auth-service — used by CI/CD to push images"
  value       = aws_ecr_repository.auth_service.repository_url
}

output "payment_service_ecr_url" {
  value = aws_ecr_repository.payment_service.repository_url
}

output "rds_endpoint" {
  description = "RDS Aurora cluster endpoint — used by apps as DB host"
  value       = module.rds.endpoint
  sensitive   = true
}
