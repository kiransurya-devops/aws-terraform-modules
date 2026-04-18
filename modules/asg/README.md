# asg Module

## Usage

```hcl
module "asg" {
  source = "github.com/kiransurya-devops/aws-terraform-modules//modules/asg"

  name = "production"
  tags = { Environment = "production" }
}
```
