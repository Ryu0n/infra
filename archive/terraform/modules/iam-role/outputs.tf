output "iam_role_arns" {
  description = "ARNs of the created IAM roles"
  value       = { for role in aws_iam_role.this : role.name => role.arn }
}

output "iam_role_names" {
  description = "Names of the created IAM roles"
  value       = [for role in aws_iam_role.this : role.name]
}
