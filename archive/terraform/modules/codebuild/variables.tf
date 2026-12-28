# variables.tf

variable "github_owner" {
  description = "Name of the GitHub repository owner (user or organization)"
  type        = string
}

variable "github_repos" {
  description = "Names of the GitHub repository"
  type        = list(string)
}

variable "github_pat_ssm_parameter_name" {
  description = "SSM Parameter Store name where GitHub PAT is stored"
  type        = string
}

variable "build_image" {
  description = "Docker image to use for the build environment"
  type        = string
  default     = "aws/codebuild/amazonlinux-x86_64-standard:5.0"
}

variable "build_compute_type" {
  description = "Compute type to use for the build environment"
  type        = string
  default     = "BUILD_GENERAL1_SMALL"
}

variable "branch_filter" {
  description = "Git branch name to trigger the webhook (e.g., main, master)"
  type        = string
  default     = "main"
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}