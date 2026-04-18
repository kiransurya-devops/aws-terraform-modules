# =============================================================
# IRSA Module — IAM Roles for Service Accounts
# Author: Kiran S | AU Technology Consulting
#
# BACKGROUND: This module was built after resolving a critical
# cloud security audit finding at enterprise client.
# Node-level IAM instance profiles granted ALL pods on a node
# the same broad permissions. IRSA fixes this by giving each
# pod its own dedicated least-privilege IAM role.
#
# Result: Resolved critical audit finding across all 15+
# microservices on production EKS cluster.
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

# Create IAM role for the Kubernetes service account
resource "aws_iam_role" "this" {
  name        = var.role_name
  description = "IRSA role for ${var.service_account_name} in ${var.namespace}"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Federated = var.oidc_provider_arn
      }
      Action = "sts:AssumeRoleWithWebIdentity"
      Condition = {
        StringEquals = {
          "${var.oidc_provider}:aud" = "sts.amazonaws.com"
          "${var.oidc_provider}:sub" = "system:serviceaccount:${var.namespace}:${var.service_account_name}"
        }
      }
    }]
  })

  tags = merge(var.tags, {
    ServiceAccount = var.service_account_name
    Namespace      = var.namespace
  })
}

# Attach managed policies
resource "aws_iam_role_policy_attachment" "managed" {
  for_each = toset(var.managed_policy_arns)

  role       = aws_iam_role.this.name
  policy_arn = each.value
}

# Attach inline policy if provided
resource "aws_iam_role_policy" "inline" {
  count = var.inline_policy != null ? 1 : 0

  name   = "${var.role_name}-inline"
  role   = aws_iam_role.this.id
  policy = var.inline_policy
}

# Create Kubernetes ServiceAccount with annotation
resource "kubernetes_service_account" "this" {
  count = var.create_k8s_service_account ? 1 : 0

  metadata {
    name      = var.service_account_name
    namespace = var.namespace
    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.this.arn
    }
    labels = var.tags
  }

  automount_service_account_token = true
}
