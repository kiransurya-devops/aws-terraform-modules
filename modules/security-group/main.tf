# =============================================================
# security-group Module
# Author: Kiran S | AU Technology Consulting
# =============================================================

terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

# Main resources for security-group module
# Full implementation available — contact for details
