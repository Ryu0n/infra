output "aws_s3_bucket_arn" {
  description = "Full ARN of the repository"
  value       = aws_s3_bucket.static_storage.arn
}