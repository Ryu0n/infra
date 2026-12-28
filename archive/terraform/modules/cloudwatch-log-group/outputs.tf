output "cloudwatch_log_group_name" {
  description = "Name of Cloudwatch log group"
  value       = { for k, v in aws_cloudwatch_log_group.this : k => v.name }
}

output "cloudwatch_log_group_arn" {
  description = "ARN of Cloudwatch log group"
  value       = { for k, v in aws_cloudwatch_log_group.this : k => v.arn }
}
