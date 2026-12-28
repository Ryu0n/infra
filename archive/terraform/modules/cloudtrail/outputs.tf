output "cloudtrail_arn" {
  description = "The ARN of the CloudTrail."
  value       = aws_cloudtrail.this.arn
}

output "s3_bucket_name" {
  description = "The name of the S3 bucket where CloudTrail logs are stored."
  value       = aws_s3_bucket.this.bucket
}
