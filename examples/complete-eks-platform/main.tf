# =============================================================
# Complete EKS Platform Example
# Author: Kiran S | AU Technology Consulting
# Shows how all modules work together
# This pattern was used in production serving 15+ microservices
# =============================================================

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = { source = "hashicorp/aws", version = "~> 5.0" }
  }
  backend "s3" {
    bucket         = "company-terraform-state"
    key            = "production/eks-platform/terraform.tfstate"
    region         = "ap-south-1"
    encrypt        = true
    dynamodb_table = "terraform-state-lock"
  }
}

locals {
  name   = "production"
  region = "ap-south-1"
  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
    Project     = "enterprise-eks-platform"
    Owner       = "platform-team"
  }
}

# Step 1: Networking Foundation
module "vpc" {
  source = "../../modules/vpc"

  name               = local.name
  cidr               = "10.0.0.0/16"
  availability_zones = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  private_subnets    = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  database_subnets   = ["10.0.201.0/24", "10.0.202.0/24", "10.0.203.0/24"]

  enable_nat_gateway       = true
  single_nat_gateway       = false
  enable_flow_logs         = true
  flow_logs_retention_days = 90

  tags = local.tags
}

# Step 2: EKS Cluster
module "eks" {
  source = "../../modules/eks-cluster"

  cluster_name       = "${local.name}-eks"
  kubernetes_version = "1.29"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnet_ids
  kms_key_arn        = aws_kms_key.eks.arn

  enable_public_endpoint = false

  tags = local.tags
}

# Step 3: Database
module "rds" {
  source = "../../modules/rds-multi-az"

  identifier         = "${local.name}-mysql"
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.database_subnet_ids
  kms_key_arn        = aws_kms_key.rds.arn
  db_name            = "appdb"
  db_username        = "admin"
  db_password        = var.db_password

  instance_class             = "db.t3.medium"
  allocated_storage          = 100
  max_allocated_storage      = 1000
  backup_retention_days      = 7
  enable_deletion_protection = true
  sns_alert_arn              = aws_sns_topic.alerts.arn

  tags = local.tags
}

# Step 4: Load Balancer
module "alb" {
  source = "../../modules/alb"

  name            = "${local.name}-alb"
  vpc_id          = module.vpc.vpc_id
  subnet_ids      = module.vpc.public_subnet_ids
  certificate_arn = var.certificate_arn
  waf_acl_arn     = aws_wafv2_web_acl.main.arn

  tags = local.tags
}

# Step 5: Terraform State Bucket
module "terraform_state" {
  source = "../../modules/s3-secure"

  bucket_name       = "company-terraform-state"
  kms_key_arn       = aws_kms_key.s3.arn
  enable_versioning = true

  lifecycle_rules = [
    {
      id      = "expire-old-versions"
      enabled = true
      noncurrent_version_expiration_days = 90
    }
  ]

  tags = local.tags
}

# Step 6: IRSA for key services
module "irsa_fluent_bit" {
  source = "../../modules/irsa"

  role_name            = "${local.name}-fluent-bit"
  namespace            = "logging"
  service_account_name = "fluent-bit"
  oidc_provider_arn    = module.eks.oidc_provider_arn
  oidc_provider        = replace(module.eks.cluster_oidc_issuer_url, "https://", "")

  inline_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = ["s3:PutObject", "s3:GetObject"]
      Resource = "${module.terraform_state.bucket_arn}/logs/*"
    }]
  })

  tags = local.tags
}

# KMS Keys
resource "aws_kms_key" "eks" {
  description             = "KMS key for EKS secrets encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = local.tags
}

resource "aws_kms_key" "rds" {
  description             = "KMS key for RDS encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = local.tags
}

resource "aws_kms_key" "s3" {
  description             = "KMS key for S3 encryption"
  deletion_window_in_days = 30
  enable_key_rotation     = true
  tags                    = local.tags
}

resource "aws_sns_topic" "alerts" {
  name              = "${local.name}-alerts"
  kms_master_key_id = aws_kms_key.s3.id
  tags              = local.tags
}
