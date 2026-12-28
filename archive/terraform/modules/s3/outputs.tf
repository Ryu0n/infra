output "bucket_ids" {
  description = "The IDs of the S3 buckets"
  value       = { for k, v in aws_s3_bucket.this : k => v.id }
}

output "bucket_arns" {
  description = "The ARNs of the S3 buckets"
  value       = { for k, v in aws_s3_bucket.this : k => v.arn }
}

output "bucket_regional_domain_names" {
  description = "The ARNs of the S3 buckets"
  value       = { for k, v in aws_s3_bucket.this : k => v.bucket_regional_domain_name }
}

output "bucket_versioning" {
  description = "Versioning for each S3 bucket"
  value       = { for k, v in aws_s3_bucket_versioning.this : k => try(v.versioning_configuration, {}) }
}
