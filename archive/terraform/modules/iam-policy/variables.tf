variable "create_policy" {
  description = "Whether to create the IAM policy"
  type        = bool
  default     = true
}

variable "policies" {
  description = "A map of IAM policies to create"
  type = map(object({
    name_prefix = string
    path        = string
    description = string
    policy      = string
    tags        = map(string)
  }))
  default = {}
}
