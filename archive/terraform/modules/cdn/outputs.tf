output "acm_certificate_arn" {
  description = "The ARN of the ACM certificate"
  value       = module.acm.acm_certificate_arn
}

output "acm_certificate_domain_validation_options" {
  description = "Domain validation options for the ACM certificate"
  value       = module.acm.acm_certificate_domain_validation_options
}

output "acm_distinct_domain_names" {
  description = "Distinct domain names for the ACM certificate"
  value       = module.acm.distinct_domain_names
}

output "cloudfront_distribution_id" {
  description = "The ID of the CloudFront distribution"
  value       = module.cloudfront.cloudfront_distribution_id
}

output "cloudfront_distribution_hosted_zone_id" {
  description = "The ID of the CloudFront distribution"
  value       = module.cloudfront.cloudfront_distribution_hosted_zone_id
}

output "cloudfront_distribution_domain_name" {
  description = "The domain name of the CloudFront distribution"
  value       = module.cloudfront.cloudfront_distribution_domain_name
}

output "cloudfront_origin_access_control_id" {
  description = "The ID of the CloudFront origin access control"
  value       = module.cloudfront.cloudfront_origin_access_controls_ids[0]
}

output "s3_bucket_id" {
  description = "The ID of the S3 bucket for CDN"
  value       = var.create_s3_bucket ? aws_s3_bucket.cdn[0].id : data.aws_s3_bucket.cdn[0].id
}

output "s3_bucket_arn" {
  description = "The ARN of the S3 bucket for CDN"
  value       = var.create_s3_bucket ? aws_s3_bucket.cdn[0].arn : data.aws_s3_bucket.cdn[0].arn
}

output "s3_bucket_domain_name" {
  description = "The domain name of the S3 bucket for CDN"
  value       = var.create_s3_bucket ? aws_s3_bucket.cdn[0].bucket_domain_name : data.aws_s3_bucket.cdn[0].bucket_domain_name
}

output "waf_arn" {
  description = "The ARN of the WAF"
  value       = var.create_waf_protection ? aws_wafv2_web_acl.cdn[0].arn : null
}

output "waf_name" {
  description = "The name of the WAF"
  value       = var.create_waf_protection ? aws_wafv2_web_acl.cdn[0].name : null
}
output "guardduty_malware_protection_arn" {
  description = "ARN of the GuardDuty Malware Protection Plan"
  value       = var.create_guardduty_protection ? module.guardduty[0].guardduty_malware_protection_arn : null
}

output "guardduty_malware_protection_created_at" {
  description = "Created Date of the GuardDuty Malware Protection Plan"
  value       = var.create_guardduty_protection ? module.guardduty[0].guardduty_malware_protection_created_at : null
}

output "guardduty_malware_protection_id" {
  description = "ID of the GuardDuty Malware Protection Plan"
  value       = var.create_guardduty_protection ? module.guardduty[0].guardduty_malware_protection_id : null
}

output "guardduty_malware_protection_status" {
  description = "Status of the GuardDuty Malware Protection Plan"
  value       = var.create_guardduty_protection ? module.guardduty[0].guardduty_malware_protection_status : null
}

output "guardduty_iam_role_arn" {
  description = "ARN of the IAM role used by GuardDuty Malware Protection"
  value       = var.create_guardduty_protection ? module.guardduty[0].guardduty_iam_role_arn : null
}

output "guardduty_iam_policy_arn" {
  description = "ARN of the IAM policy used by GuardDuty Malware Protection"
  value       = var.create_guardduty_protection ? module.guardduty[0].guardduty_iam_policy_arn : null
}

output "cloudfront_public_key_id" {
  description = "The ID of the CloudFront public key"
  value       = var.create_cloudfront_key ? module.cloudfront_key[0].cloudfront_public_key_id : null
}

output "cloudfront_public_key_name" {
  description = "The name of the CloudFront public key"
  value       = var.create_cloudfront_key ? module.cloudfront_key[0].cloudfront_public_key_name : null
}

output "cloudfront_key_group_id" {
  description = "The ID of the CloudFront key group"
  value       = var.create_cloudfront_key ? module.cloudfront_key[0].cloudfront_key_group_id : null
}

output "cloudfront_key_group_name" {
  description = "The name of the CloudFront key group"
  value       = var.create_cloudfront_key ? module.cloudfront_key[0].cloudfront_key_group_name : null
}
