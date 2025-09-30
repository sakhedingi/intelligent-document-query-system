provider "aws" {
  region = "us-west-2"  # Change this to your desired region
}

# ─────────────────────────────────────────────────────────────
# Commented out custom VPC module
# module "vpc" {
#   source  = "terraform-aws-modules/vpc/aws"
#   version = "~> 5.0"
#
#   name = "bedrock-poc-vpc"
#   cidr = "10.0.0.0/16"
#
#   azs             = ["us-west-1a", "us-west-1b", "us-west-1c"]
#   private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
#   public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
#
#   enable_nat_gateway = true
#   single_nat_gateway = true
#
#   enable_dns_hostnames = true
#   enable_dns_support   = true
#
#   tags = {
#     Terraform   = "true"
#     Environment = "dev"
#   }
# }
# ─────────────────────────────────────────────────────────────

# Use default VPC instead
data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

module "aurora_serverless" {
  source = "../modules/database"

  cluster_identifier = "my-aurora-serverless"

  # Commented out custom VPC references
  # vpc_id     = module.vpc.vpc_id
  # subnet_ids = module.vpc.private_subnets

  # Replaced with default VPC and subnets
  vpc_id     = data.aws_vpc.default.id
  subnet_ids = data.aws_subnets.default.ids

  database_name       = "myapp"
  master_username     = "dbadmin"
  max_capacity        = 1
  min_capacity        = 0.5
  allowed_cidr_blocks = ["10.0.0.0/16"]
}

data "aws_caller_identity" "current" {}

resource "random_id" "bucket_suffix" {
  byte_length = 4
}

locals {
  bucket_name = "bedrock-kb-${data.aws_caller_identity.current.account_id}-${random_id.bucket_suffix.hex}"
}

module "s3_bucket" {
  source  = "terraform-aws-modules/s3-bucket/aws"
  version = "~> 3.0"

  bucket        = local.bucket_name
  acl           = "private"
  force_destroy = true

  control_object_ownership = true
  object_ownership         = "BucketOwnerPreferred"

  versioning = {
    enabled = true
  }

  server_side_encryption_configuration = {
    rule = {
      apply_server_side_encryption_by_default = {
        sse_algorithm = "AES256"
      }
    }
  }

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  tags = {
    Terraform   = "true"
    Environment = "dev"
  }
}