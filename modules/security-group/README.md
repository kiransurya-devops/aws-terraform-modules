# security-group Module

## Usage

```hcl
module "security-group" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/security-group"

  name = "production"
  tags = { Environment = "production" }
}
```
