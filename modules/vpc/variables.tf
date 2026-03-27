variable "environment" { type = string }
variable "cidr_block"  { type = string }
variable "azs"         { type = list(string) }

output "vpc_id"              { value = aws_vpc.main.id }
output "public_subnet_ids"   { value = aws_subnet.public[*].id }
output "private_subnet_ids"  { value = aws_subnet.private[*].id }
output "private_subnet_cidrs" {
  value       = aws_subnet.private[*].cidr_block
  description = "CIDR blocks of private subnets — passed to RDS security group ingress rule"
}
