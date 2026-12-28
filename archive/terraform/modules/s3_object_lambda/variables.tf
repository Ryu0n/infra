variable "s3_bucket_name" {
  description = "The name of the bucket."
  type        = string
}

variable "s3_access_point_name" {
  description = "The name of the s3 access point."
  type        = string
}

variable "s3_object_lambda_access_point_name" {
  description = "The name of the object lambda access point."
  type        = string
}

variable "s3_object_lambda_allowed_features" {
  description = "GetObject-Range, GetObject-PartNumber."
  type        = list(string)
}

variable "lambda_function_arn" {
  description = "The arn of the lambda function"
  type        = string
}

variable "cloudfront_distribution_arn" {
  description = "The arn of the cloudfront distribution"
  type        = string
}
