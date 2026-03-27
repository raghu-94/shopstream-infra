aws_region         = "ap-south-1"
environment        = "dev"
vpc_cidr           = "10.0.0.0/16"
availability_zones = ["ap-south-1a", "ap-south-1b"]

# EKS — small instances for dev to save cost
kubernetes_version = "1.29"
eks_instance_type  = "t3.medium"
eks_desired_nodes  = 2
eks_min_nodes      = 1
eks_max_nodes      = 3

# RDS — smallest instance for dev
rds_instance_class  = "db.t3.medium"
rds_instance_count  = 1
