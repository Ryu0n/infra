variable "name_prefix" {
  description = "The name prefix"
  type        = string
}

variable "name_prefix_region" {
  description = "The regional name prefix"
  type        = string
}

variable "buckets" {
  description = "A list of S3 bucket configurations"
  type = map(object({
    expected_bucket_owner = optional(string)
    cors_rules = optional(list(object({
      id              = optional(string)
      allowed_methods = list(string)
      allowed_origins = list(string)
      allowed_headers = list(string)
      expose_headers  = list(string)
      max_age_seconds = optional(number)
    })))
    versioning = object({
      status     = string
      mfa        = optional(string)
      mfa_delete = optional(string)
    })
    guardduty_protection = object({
      object_prefixes = list(string)
      tagging_status  = string
    })
  }))
}
