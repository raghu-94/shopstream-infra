aws_region          = "ap-south-1"
aws_account_id      = "REPLACE_WITH_YOUR_ACCOUNT_ID"
github_org          = "raghu-94"
github_repo         = "shopstream-infra"

vpc_cidr            = "10.1.0.0/16"
availability_zones  = ["ap-south-1a", "ap-south-1b"]

kubernetes_version  = "1.29"
eks_instance_type   = "t3.medium"
eks_desired_nodes   = 2
eks_min_nodes       = 1
eks_max_nodes       = 4

rds_instance_class  = "db.r6g.large"
rds_engine_version  = "15.4"
