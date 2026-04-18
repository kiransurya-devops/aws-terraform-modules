# VPC Module

Creates a production-grade AWS VPC with public/private/database subnets,
NAT Gateways, Internet Gateway, Route Tables, and VPC Flow Logs.

## Features
- Multi-AZ public and private subnets
- Isolated database subnet tier
- One NAT Gateway per AZ for high availability (configurable)
- VPC Flow Logs to CloudWatch for security compliance
- Kubernetes-ready subnet tags for ALB and Karpenter auto-discovery

## Usage

```hcl
module "vpc" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/vpc"

  name               = "production"
  cidr               = "10.0.0.0/16"
  availability_zones = ["ap-south-1a", "ap-south-1b", "ap-south-1c"]
  private_subnets    = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets     = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]
  database_subnets   = ["10.0.201.0/24", "10.0.202.0/24", "10.0.203.0/24"]

  enable_nat_gateway       = true
  single_nat_gateway       = false
  enable_flow_logs         = true
  flow_logs_retention_days = 90

  tags = {
    Environment = "production"
    ManagedBy   = "terraform"
  }
}
```

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|----------|
| name | Name prefix for resources | string | — | yes |
| cidr | VPC CIDR block | string | 10.0.0.0/16 | no |
| availability_zones | List of AZs | list(string) | — | yes |
| private_subnets | Private subnet CIDRs | list(string) | [] | no |
| public_subnets | Public subnet CIDRs | list(string) | [] | no |
| database_subnets | Database subnet CIDRs | list(string) | [] | no |
| enable_nat_gateway | Create NAT Gateway | bool | true | no |
| single_nat_gateway | One NAT for all AZs | bool | false | no |
| enable_flow_logs | Enable VPC Flow Logs | bool | true | no |

## Outputs

| Name | Description |
|------|-------------|
| vpc_id | VPC ID |
| private_subnet_ids | List of private subnet IDs |
| public_subnet_ids | List of public subnet IDs |
| database_subnet_ids | List of database subnet IDs |
| nat_public_ips | Public IPs of NAT Gateways |
