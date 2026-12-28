output "private_key_ssm_arns" {
  description = "The ARN of the SSM Parameter where the private key is stored"
  value       = { for k, v in aws_ssm_parameter.private_key : k => v.arn }
}

output "private_key_ssm_names" {
  description = "The name of the SSM Parameter where the private key is stored"
  value       = { for k, v in aws_ssm_parameter.private_key : k => v.name }
}

output "public_key_id_ssm_arns" {
  description = "The ARN of the SSM Parameter where the private key is stored"
  value       = { for k, v in aws_ssm_parameter.public_key_id : k => v.arn }
}

output "public_key_id_ssm_names" {
  description = "The name of the SSM Parameter where the private key is stored"
  value       = { for k, v in aws_ssm_parameter.public_key_id : k => v.name }
}

output "cloudfront_public_key_id" {
  description = "The ID of the CloudFront public key"
  value       = aws_cloudfront_public_key.this.id
}

output "cloudfront_public_key_name" {
  description = "The name of the CloudFront public key"
  value       = aws_cloudfront_public_key.this.name
}

output "cloudfront_key_group_id" {
  description = "The ID of the CloudFront key group"
  value       = aws_cloudfront_key_group.this.id
}

output "cloudfront_key_group_name" {
  description = "The name of the CloudFront key group"
  value       = aws_cloudfront_key_group.this.name
}

output "generated_private_key_pem" {
  description = "The generated RSA private key in PEM format"
  value       = tls_private_key.this.private_key_pem
  sensitive   = true
}

output "generated_public_key_pem" {
  description = "The generated RSA public key in PEM format"
  value       = tls_private_key.this.public_key_pem
}
