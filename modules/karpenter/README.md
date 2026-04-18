# karpenter Module

## Usage

```hcl
module "karpenter" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/karpenter"

  name = "production"
  tags = { Environment = "production" }
}
```
