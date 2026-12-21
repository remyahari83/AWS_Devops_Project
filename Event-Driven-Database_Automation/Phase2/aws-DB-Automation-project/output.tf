# =========================================================
# VPC OUTPUTS
# =========================================================

output "vpc_id" {
  description = "ID of the EKS VPC"
  value       = module.vpc.vpc_id
}

output "private_subnets" {
  description = "Private subnet IDs"
  value       = module.vpc.private_subnets
}

output "public_subnets" {
  description = "Public subnet IDs"
  value       = module.vpc.public_subnets
}

output "nat_gateway_ids" {
  description = "NAT Gateway IDs"
  value       = module.vpc.natgw_ids
}


output "request_bucket_name" {
  value = aws_s3_bucket.requests.bucket
}

output "backup_bucket_name" {
  value = aws_s3_bucket.backups.bucket
}

output "request_bucket_arn" {
  value = aws_s3_bucket.requests.arn
}

output "backup_bucket_arn" {
  value = aws_s3_bucket.backups.arn
}

output "lambda_function_name" {
  value = aws_lambda_function.database_trigger.function_name
}