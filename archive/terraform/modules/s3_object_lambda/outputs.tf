output "s3_access_point_arn" {
  description = "The ARN of the S3 Access Point"
  value       = aws_s3_access_point.this.arn
}

output "s3_access_point_alias" {
  description = "The Alias of the S3 Access Point"
  value       = aws_s3_access_point.this.alias
}

output "s3_access_point_domain_name" {
  description = "The DNS domain name of the S3 Access Point"
  value       = aws_s3_access_point.this.domain_name
}

output "s3_access_point_endpoints" {
  description = "The VPC endpoints for the S3 Access Point"
  value       = aws_s3_access_point.this.endpoints
}

output "s3_access_point_id" {
  description = "The For Access Point of an AWS Partition S3 Bucket, the AWS account ID and access point name separated by a colon"
  value       = aws_s3_access_point.this.id
}

output "s3_access_point_network_origin" {
  description = "The Indicates whether this access point allows access from the public Internet"
  value       = aws_s3_access_point.this.network_origin
}

output "s3_object_lambda_access_point_arn" {
  description = "The ARN of the S3 Object Lambda Access Point"
  value       = aws_s3control_object_lambda_access_point.this.arn
}

output "s3_object_lambda_access_point_id" {
  description = "The ID of the S3 Object Lambda Access Point"
  value       = aws_s3control_object_lambda_access_point.this.id
}

output "s3_object_lambda_access_point_alias" {
  description = "The Alias for the S3 Object Lambda Access Point"
  value       = aws_s3control_object_lambda_access_point.this.alias
}

output "s3_access_point_policy" {
  description = "The IAM policy document for the S3 Access Point"
  value       = data.aws_iam_policy_document.access_point.json
}

output "s3_object_lambda_access_point_policy" {
  description = "The IAM policy document for the S3 Object Lambda Access Point"
  value       = data.aws_iam_policy_document.object_lambda.json
}
