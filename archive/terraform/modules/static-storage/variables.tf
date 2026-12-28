variable "env" {
  description = "prd, stg, dev, all, arc"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "Short Region like apn2 (ap-northeast-2)"
  type        = string
  default     = "apn2"
}

variable "service_name" {
  description = "The project or product name"
  type        = string
  default     = "test"
}

variable "service_owner" {
  description = "Service Management team or part"
  type        = string
  default     = "DEV"
}

variable "aws_region" {
  description = "The AWS region to deploy the shard storage layer into"
  type        = string
  default     = "ap-northeast-2"
}

variable "s3_bucket_name" {
  description = "The s3 bucket name"
  type        = string
}

variable "create_waf_web_acl" {
  description = "Whether to create a new WAF for CloudFront distribution"
  type        = bool
  default     = false
}

variable "waf_cloudwatch_metrics_enabled" {
  description = "Whether to create a WAF cloudwatch metrics"
  type        = bool
  default     = false
}

variable "waf_rule_cloudwatch_enabled" {
  description = "Whether to create a WAF rule cloudwatch metrics"
  type        = bool
  default     = false
}

locals {
  name_prefix = "${var.env}-${var.region}-${var.service_name}"
}