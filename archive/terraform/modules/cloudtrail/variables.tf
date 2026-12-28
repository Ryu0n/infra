variable "bucket_name" {
  description = "The name of the S3 bucket where CloudTrail logs will be stored."
  type        = string
}

variable "cloudtrail_name" {
  description = "The name of the CloudTrail."
  type        = string
}

variable "is_multi_region_trail" {
  description = "Whether the trail is created in all regions or just the region where it is created."
  type        = bool
  default     = false
}

variable "enable_logging" {
  description = "Enable logging for the trail."
  type        = bool
  default     = true
}
