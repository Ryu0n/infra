variable "function_name" {
  description = "The name of the function."
  type        = string
}

variable "repository_name" {
  description = "The name of the ECR."
  type        = string
}

variable "repository_image_tag_mutability" {
  description = "The tag mutability setting for the repository."
  type        = string
  default     = "IMMUTABLE"
}

variable "lambda_name" {
  description = "The name of the lambda function."
  type        = string
}

variable "lambda_description" {
  description = "The description of the lambda function"
  type        = string
  default     = ""
}

variable "lambda_memory_size" {
  description = "The size of the lambda function memory."
  type        = number
  default     = 128
}

variable "lambda_storage_size" {
  description = "The size of the lambda function storage."
  type        = number
  default     = 512
}

variable "lambda_timeout" {
  description = "The timeout of the lambda function."
  type        = number
  default     = 3
}

variable "lambda_custom_policy_name" {
  description = "The name of the policy for lambda function."
  type        = string
  default     = null
}

variable "lambda_custom_policy_json" {
  description = "Custom IAM policy in JSON format for lambda function."
  type        = string
  default     = null
}

variable "lambda_attach_policies" {
  description = "Is attach policies?"
  type        = bool
  default     = false
}

variable "lambda_policies" {
  description = "The List of the lambda function extra policies."
  type        = list(string)
  default     = []
}

variable "iam_role_github_actions_name" {
  description = "The name of the role for github actions."
  type        = string
}
