variable "environment"           { type = string }
variable "aws_region"            { type = string; default = "ap-south-1" }
variable "aws_account_id"        { type = string }
variable "github_org"            { type = string; description = "GitHub organisation or username" }
variable "github_repo"           { type = string; description = "Repository name, e.g. shopstream-infra" }
variable "eks_oidc_provider_arn" { type = string; description = "EKS OIDC provider ARN from the EKS module output" }
variable "eks_oidc_issuer"       { type = string; description = "EKS OIDC issuer URL (without https://)" }
