# efs Module

## Usage

```hcl
module "efs" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/efs"

  name = "production"
  tags = { Environment = "production" }
}
```
