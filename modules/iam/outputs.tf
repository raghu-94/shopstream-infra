output "github_actions_role_arn"   { value = aws_iam_role.github_actions.arn; description = "Set as AWS_ROLE_ARN in GitHub repo secrets" }
output "external_secrets_role_arn" { value = aws_iam_role.external_secrets.arn; description = "Annotate the ESO service account with this ARN" }
output "terraform_state_bucket"    { value = aws_s3_bucket.terraform_state.id }
output "terraform_lock_table"      { value = aws_dynamodb_table.terraform_lock.name }
