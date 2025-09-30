output "db_endpoint" {
  value = module.aurora_serverless.cluster_endpoint
}

output "db_reader_endpoint" {
  value = module.aurora_serverless.cluster_reader_endpoint
}

# Commented out custom VPC outputs
# output "vpc_id" {
#   value = module.vpc.vpc_id
# }

# output "private_subnet_ids" {
#   value = module.vpc.private_subnets
# }

# output "public_subnet_ids" {
#   value = module.vpc.public_subnets
# }

# Replaced with default VPC outputs
output "vpc_id" {
  value = data.aws_vpc.default.id
}

output "default_subnet_ids" {
  value = data.aws_subnets.default.ids
}

output "aurora_endpoint" {
  value = module.aurora_serverless.cluster_endpoint
}

output "aurora_arn" {
  value = module.aurora_serverless.database_arn
}

output "rds_secret_arn" {
  value = module.aurora_serverless.database_secretsmanager_secret_arn
}

output "s3_bucket_name" {
  value = module.s3_bucket.s3_bucket_arn
}