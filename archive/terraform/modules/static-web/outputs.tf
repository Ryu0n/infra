output "aws_s3_bucket_arn" {
  description = "Full ARN of the repository"
  value       = aws_s3_bucket.site.arn
}

output "website_domain_name" {
  description = "The domain name of the website"
  value       = var.website_domain_name
}