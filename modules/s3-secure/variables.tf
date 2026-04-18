variable "bucket_name" {
  description = "Name of the S3 bucket"
  type        = string
}

variable "force_destroy" {
  description = "Allow bucket deletion with objects inside"
  type        = bool
  default     = false
}

variable "kms_key_arn" {
  description = "KMS key ARN for bucket encryption. Uses AES256 if null."
  type        = string
  default     = null
}

variable "enable_versioning" {
  description = "Enable S3 versioning for recovery and audit"
  type        = bool
  default     = true
}

variable "logging_bucket" {
  description = "S3 bucket name to send access logs to"
  type        = string
  default     = null
}

variable "lifecycle_rules" {
  description = "List of lifecycle rules for cost management"
  type = list(object({
    id      = string
    enabled = bool
    transitions = optional(list(object({
      days          = number
      storage_class = string
    })), [])
    expiration_days                  = optional(number)
    noncurrent_version_expiration_days = optional(number)
  }))
  default = []
}

variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {}
}
