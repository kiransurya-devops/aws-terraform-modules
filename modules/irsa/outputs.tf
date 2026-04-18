output "role_arn" {
  description = "ARN of the IAM role for the service account"
  value       = aws_iam_role.this.arn
}

output "role_name" {
  description = "Name of the IAM role"
  value       = aws_iam_role.this.name
}

output "service_account_annotation" {
  description = "Annotation to add to Kubernetes ServiceAccount"
  value       = "eks.amazonaws.com/role-arn: ${aws_iam_role.this.arn}"
}
