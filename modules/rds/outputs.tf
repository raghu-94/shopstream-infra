output "cluster_endpoint"       { value = aws_rds_cluster.main.endpoint }
output "reader_endpoint"        { value = aws_rds_cluster.main.reader_endpoint }
output "cluster_identifier"     { value = aws_rds_cluster.main.cluster_identifier }
output "database_name"          { value = aws_rds_cluster.main.database_name }
output "master_user_secret_arn" { value = aws_rds_cluster.main.master_user_secret[0].secret_arn; description = "ARN of the Secrets Manager secret holding the master password" }
output "security_group_id"      { value = aws_security_group.rds.id }
