# irsa Module

## Usage

```hcl
module "irsa" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/irsa"

  name = "production"
  tags = { Environment = "production" }
}
```
