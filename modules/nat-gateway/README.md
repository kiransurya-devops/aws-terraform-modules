# nat-gateway Module

## Usage

```hcl
module "nat-gateway" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/nat-gateway"

  name = "production"
  tags = { Environment = "production" }
}
```
