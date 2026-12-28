variable "env" {
  description = "The environment name (e.g. dev, stg, prd)"
  type        = string
  default     = "dev"
}

variable "service_name" {
  description = "The Service Name"
  type        = string
}

variable "name_prefix" {
  description = "The name prefix"
  type        = string
}

variable "name_prefix_region" {
  description = "The regional name prefix"
  type        = string
}

variable "aws_account_name" {
  description = "The AWS Account Name"
  type        = string
}

locals {
  cf_name        = "${var.name_prefix}-cf"
  s3_bucket_name = "${var.name_prefix_region}-s3-data"
  s3_oac_name    = "${var.name_prefix_region}-oac-s3"
  s3_origin_name = "${var.name_prefix_region}-origin-s3"
  waf_name       = "${var.name_prefix}-waf-cf"
  cdn_host_name  = var.env == "prd" ? "cdn.${var.domain_name}" : "${var.env}.cdn.${var.domain_name}"

  s3_access_point_name               = "${local.s3_bucket_name}-access-point"
  s3_object_lambda_access_point_name = "${var.name_prefix_region}-s3-obj-lmb-access-point"
  s3_object_lambda_oac_name          = "${var.name_prefix_region}-oac-s3-obj-lmb"
  s3_object_labmda_origin_name       = "${var.name_prefix_region}-origin-s3-obj-lmb"
}

## ACM
variable "domain_name" {
  description = "The domain name for the ACM certificate"
  type        = string
}

variable "zone_id" {
  description = "The Route 53 Hosted Zone ID"
  type        = string
}

### S3
variable "create_s3_bucket" {
  description = "Whether to create an S3 bucket or use an existing one"
  type        = bool
  default     = true
}

variable "create_s3_object_lambda" {
  description = "Is create S3 Object Lambda?"
  type        = bool
  default     = false
}

variable "cf_oac_allowed_s3_paths" {
  description = "The List for allowed s3 paths with oac. (e.g. /public)"
  type        = list(string)
  default     = [""]

}

variable "s3_custom_policies" {
  description = "Additional custom policy statements for the S3 bucket"
  type = list(object({
    sid = string
    principals = list(object({
      type        = string
      identifiers = list(string)
    }))
    actions   = list(string)
    resources = list(string)
    conditions = list(object({
      test     = string
      variable = string
      values   = list(string)
    }))
  }))
  default = []
}

variable "s3_object_lambda_allowed_features" {
  description = "GetObject-Range, GetObject-PartNumber."
  type        = list(string)
  default     = null
}

variable "lambda_function_arn" {
  description = "The Arn of lambda function"
  type        = string
  default     = null
}
variable "s3_log_bucket_name" {
  description = "The name of the S3 bucket for logs"
  type        = string
}

variable "expected_bucket_owner" {
  description = "The AWS account ID of the expected bucket owner"
  type        = string
  default     = null
}

variable "cors_rules" {
  description = "CORS rules for the S3 bucket"
  type = list(object({
    id              = optional(string)
    allowed_methods = list(string)
    allowed_origins = list(string)
    allowed_headers = optional(list(string))
    expose_headers  = optional(list(string))
    max_age_seconds = optional(number)
  }))
  default = [
    {
      allowed_headers = ["*"]
      allowed_origins = ["*"]
      allowed_methods = ["GET", "PUT", "HEAD"]
    }
  ]
}

variable "versioning" {
  description = "Versioning configuration for the S3 bucket"
  type = object({
    status     = optional(string, "Enabled")
    mfa_delete = optional(string, "Disabled")
    mfa        = optional(string)
  })
  default = {
    status     = "Enabled"
    mfa_delete = "Disabled"
    mfa        = null
  }
}

### CF
variable "enabled" {
  description = "Whether the CloudFront distribution is enabled"
  type        = bool
  default     = true
}

variable "is_ipv6_enabled" {
  description = "Whether IPv6 is enabled for the CloudFront distribution"
  type        = bool
  default     = true
}

variable "price_class" {
  description = "The price class for the CloudFront distribution"
  type        = string
  default     = "PriceClass_100"
}

variable "retain_on_delete" {
  description = "Whether to retain the CloudFront distribution on delete"
  type        = bool
  default     = false
}

variable "wait_for_deployment" {
  description = "Whether to wait for the CloudFront distribution deployment"
  type        = bool
  default     = false
}

variable "default_cache_behavior_option" {
  type = object({
    compress                   = optional(bool, true)
    viewer_protocol_policy     = optional(string, "redirect-to-https")
    allowed_methods            = optional(list(string), ["GET", "HEAD"])
    cached_methods             = optional(list(string), ["GET", "HEAD"])
    cache_policy_id            = optional(string, "658327ea-f89d-4fab-a63d-7e88639e58f6")
    origin_request_policy_id   = optional(string, "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf")
    response_headers_policy_id = optional(string, "5cc3b908-e619-4b99-88e5-2cf7f45965bd")
  })
  default = {}
}

variable "ordered_cache_behavior" {
  description = "An ordered list of cache behaviors for the CloudFront distribution"
  type        = any
  default     = []
}

variable "custom_error_response" {
  description = "Custom error response for the CloudFront distribution"
  type        = any
  default     = {}
}

### Security
variable "create_waf_protection" {
  description = "Is create AWS WAF protection?"
  type        = bool
  default     = false
}

variable "create_guardduty_protection" {
  description = "Is create AWS Guardduty s3 malware protection plan?"
  type        = bool
  default     = false
}

variable "create_cloudfront_key" {
  description = "Is create key for AWS Cloudfront signed url?"
  type        = bool
  default     = false
}

variable "object_prefixes" {
  description = "List of object prefixes to scan within the S3 bucket"
  type        = list(string)
  default     = []
}

variable "tagging_status" {
  description = "ENABLED or DISABLED tagging for scanned S3 objects"
  type        = string
  default     = "ENABLED"
}

variable "ssm_cf_private_key_names" {
  description = "The name list of cloudfront private key in SSM parameter store"
  type        = list(string)
  default     = null
}

variable "ssm_cf_public_key_id_names" {
  description = "The name list of cloudfront public key id in SSM parameter store"
  type        = list(string)
  default     = null
}

variable "cf_public_key_name" {
  description = "The name of cloudfront public key"
  type        = string
  default     = null
}

variable "cf_key_group_name" {
  description = "The name of cloudfront key group"
  type        = string
  default     = null
}
