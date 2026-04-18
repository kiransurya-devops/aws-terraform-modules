# S3 Secure Bucket Module

Creates an S3 bucket with all security best practices enforced by default.

## Security Features (Always On)
- Block all public access (4 settings)
- Server-side encryption (KMS or AES256)
- TLS-only bucket policy (denies HTTP)
- Versioning enabled

## Optional Features
- Access logging to audit bucket
- Lifecycle rules for cost management
- Custom KMS key

## Usage

```hcl
module "terraform_state" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/s3-secure"

  bucket_name       = "company-terraform-state"
  kms_key_arn       = aws_kms_key.main.arn
  enable_versioning = true

  lifecycle_rules = [
    {
      id      = "archive-old-versions"
      enabled = true
      noncurrent_version_expiration_days = 90
    }
  ]

  tags = { Environment = "production" }
}
```
