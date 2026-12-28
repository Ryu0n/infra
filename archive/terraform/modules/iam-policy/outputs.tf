output "id" {
  description = "The IDs of the policies"
  value       = { for k, v in aws_iam_policy.policy : k => v.id }
}

output "arn" {
  description = "The ARNs assigned by AWS to these policies"
  value       = { for k, v in aws_iam_policy.policy : k => v.arn }
}

output "description" {
  description = "The descriptions of the policies"
  value       = { for k, v in aws_iam_policy.policy : k => v.description }
}

output "name" {
  description = "The names of the policies"
  value       = { for k, v in aws_iam_policy.policy : k => v.name }
}

output "path" {
  description = "The paths of the policies in IAM"
  value       = { for k, v in aws_iam_policy.policy : k => v.path }
}

output "policy" {
  description = "The policy documents"
  value       = { for k, v in aws_iam_policy.policy : k => v.policy }
}
