# Contributing to AWS Terraform Modules

## Adding a New Module

1. Create folder: `modules/<module-name>/`
2. Required files:
   - `main.tf` — resource definitions
   - `variables.tf` — all inputs with descriptions
   - `outputs.tf` — all outputs with descriptions
   - `README.md` — usage example and input/output tables

## Module Standards

- All variables must have a `description`
- All outputs must have a `description`
- Sensitive outputs must be marked `sensitive = true`
- All resources must use `var.tags`
- Run `terraform fmt` before committing
- Run `terraform validate` before committing

## Pull Request Process

1. Fork the repository
2. Create feature branch: `git checkout -b feat/add-elasticache-module`
3. Make changes following standards above
4. Run CI locally: `terraform fmt -check -recursive && terraform validate`
5. Submit PR with description of what the module does
