variable "aws_region"          { type = string }
variable "aws_account_id"      { type = string }
variable "github_org"          { type = string }
variable "github_repo"         { type = string }
variable "vpc_cidr"            { type = string }
variable "availability_zones"  { type = list(string) }
variable "kubernetes_version"  { type = string; default = "1.29" }
variable "eks_instance_type"   { type = string }
variable "eks_desired_nodes"   { type = number }
variable "eks_min_nodes"       { type = number }
variable "eks_max_nodes"       { type = number }
variable "rds_instance_class"  { type = string }
variable "rds_engine_version"  { type = string; default = "15.4" }
