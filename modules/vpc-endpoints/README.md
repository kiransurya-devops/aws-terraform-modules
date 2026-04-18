# vpc-endpoints Module

## Usage

```hcl
module "vpc-endpoints" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/vpc-endpoints"

  name = "production"
  tags = { Environment = "production" }
}
```
