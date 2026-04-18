variable "db_password" {
  description = "RDS master password — provide via environment or Vault"
  type        = string
  sensitive   = true
}

variable "certificate_arn" {
  description = "ACM certificate ARN for ALB HTTPS"
  type        = string
}
