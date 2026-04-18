variable "name" {
  description = "Name for the ALB and related resources"
  type        = string
}

variable "vpc_id" {
  description = "VPC ID where ALB will be created"
  type        = string
}

variable "subnet_ids" {
  description = "Subnet IDs for ALB (public for internet-facing)"
  type        = list(string)
}

variable "internal" {
  description = "Set true for internal ALB, false for internet-facing"
  type        = bool
  default     = false
}

variable "certificate_arn" {
  description = "ACM certificate ARN for HTTPS listener"
  type        = string
}

variable "target_port" {
  description = "Port on target instances/pods"
  type        = number
  default     = 8080
}

variable "target_type" {
  description = "ALB target type: instance, ip, or lambda"
  type        = string
  default     = "ip"
}

variable "health_check_path" {
  description = "Health check endpoint path"
  type        = string
  default     = "/health"
}

variable "allowed_cidr_blocks" {
  description = "CIDR blocks allowed to reach the ALB"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "access_logs_bucket" {
  description = "S3 bucket for ALB access logs"
  type        = string
  default     = null
}

variable "waf_acl_arn" {
  description = "WAF Web ACL ARN to associate with ALB"
  type        = string
  default     = null
}

variable "enable_deletion_protection" {
  description = "Prevent ALB from being deleted"
  type        = bool
  default     = true
}

variable "tags" {
  description = "Tags for all resources"
  type        = map(string)
  default     = {}
}
