output "admin_group_arn" {
  value       = var.create_admin_group ? aws_iam_group.admin[0].arn : null
  description = "The ARN of the admin IAM group"
}

output "developer_group_arn" {
  value       = var.create_developer_group ? aws_iam_group.developer[0].arn : null
  description = "The ARN of the developer IAM group"
}

output "ai_group_arn" {
  value       = var.create_ai_group ? aws_iam_group.ai[0].arn : null
  description = "The ARN of the AI IAM group"
}

output "llmops_group_arn" {
  value       = var.create_llmops_group ? aws_iam_group.llmops[0].arn : null
  description = "The ARN of the llmops IAM group"
}

output "developer_policy_arn" {
  value       = var.create_developer_group ? aws_iam_policy.developer[0].arn : null
  description = "The ARN of the developer IAM policy"
}

output "ai_policy_arn" {
  value       = var.create_ai_group ? aws_iam_policy.ai[0].arn : null
  description = "The ARN of the AI IAM policy"
}

output "llmops_policy_arn" {
  value       = var.create_llmops_group ? aws_iam_policy.llmops[0].arn : null
  description = "The ARN of the llmops IAM policy"
}

output "iam_user_info" {
  value       = local.iam_user_info
  description = "Information about the created IAM users"
  sensitive   = true
}
