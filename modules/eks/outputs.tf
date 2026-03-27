output "cluster_name"     { value = aws_eks_cluster.main.name }
output "cluster_arn"      { value = aws_eks_cluster.main.arn }
output "cluster_endpoint" { value = aws_eks_cluster.main.endpoint }
output "cluster_ca"       { value = aws_eks_cluster.main.certificate_authority[0].data; sensitive = true }

# OIDC outputs — consumed by IAM module to create IRSA roles (External Secrets, GitHub Actions)
output "oidc_provider_arn" {
  value       = aws_iam_openid_connect_provider.eks.arn
  description = "OIDC provider ARN — pass to IAM module for IRSA role trust policies"
}

output "oidc_issuer" {
  value       = replace(aws_eks_cluster.main.identity[0].oidc[0].issuer, "https://", "")
  description = "OIDC issuer URL without https:// prefix — used in IAM trust policy conditions"
}

# ECR output — consumed by prod/main.tf outputs and CI/CD pipeline
output "ecr_repository_url" {
  value       = "aws_account_id.dkr.ecr.ap-south-1.amazonaws.com"
  description = "ECR base URL — full URLs are <this>/novapay/<service-name>"
}
