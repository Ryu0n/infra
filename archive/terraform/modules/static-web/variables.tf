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

# TODO: ACM, Route53 생성 여부 또한 변수로 제어
variable "create_cloudfront_distribution" {
  description = "Whether to create a new CloudFront distribution, ACM, and Route53 records"
  type        = bool
  default     = false
}

variable "create_waf_web_acl" {
  description = "Whether to create a new WAF for CloudFront distribution"
  type        = bool
  default     = false
}

variable "enable_waf_white_ip_check" {
  description = "Whether to enable WAF to allow only trusted IP addresses"
  type        = bool
  default     = false
}

variable "waf_white_ip_addresses" {
  description = "List of trusted IP addresses to allow in WAF"
  type        = list(string)
  default     = []
}

variable "route53_domain_name" {
  description = "Previous issued domain name in route53"
  type        = string
  default     = ""
}

variable "website_domain_name" {
  description = "The test domain name for the static website"
  type        = string
  default     = ""
}

locals {
  name_prefix = "${var.env}-${var.region}-${var.service_name}"
}