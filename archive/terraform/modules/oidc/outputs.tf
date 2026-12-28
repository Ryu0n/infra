output "oidc_provider_arn" {
  description = "The ARN of the OIDC provider"
  value       = module.oidc.oidc_provider_arn
}

output "oidc_provider_inline_policy_arn" {
  description = "The ARN of the inline policy attached to the OIDC role"
  value       = aws_iam_policy.this.arn
}