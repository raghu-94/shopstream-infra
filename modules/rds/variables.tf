variable "environment"        { type = string }
variable "vpc_id"             { type = string }
variable "subnet_ids"         { type = list(string) }
variable "allowed_cidr_blocks" { type = list(string); description = "CIDRs allowed to connect to RDS (EKS private subnets)" }
variable "engine_version"     { type = string; default = "15.4" }
variable "database_name"      { type = string; default = "shopstream" }
variable "master_username"    { type = string; default = "shopstream_admin" }
variable "instance_class"     { type = string; default = "db.r6g.large" }
