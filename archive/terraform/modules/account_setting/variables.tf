variable "env" {
  description = "The environment name (e.g. dev, stg, prd)"
  type        = string
  default     = "dev"
}

variable "name_prefix" {
  description = "The name prefix"
  type        = string
}

variable "name_prefix_region" {
  description = "The regional name prefix"
  type        = string
}

locals {
  doppler_role_name          = "${var.name_prefix}-role-doppler-integration"
  github_actions_role_name   = "${var.name_prefix}-role-github-actions"
  github_actions_policy_name = "${var.name_prefix}-policy-github-actions"
  telemetry_role_name        = "${var.name_prefix}-role-telemetry"
  telemetry_policy_name      = "${var.name_prefix}-policy-telemetry"

  codebuild_role_name      = "${var.name_prefix}-role-codebuild"
  codebuild_policy_name    = "${var.name_prefix}-policy-codebuild"
  codepipeline_role_name   = "${var.name_prefix}-role-codepipeline"
  codepipeline_policy_name = "${var.name_prefix}-policy-codepipeline"
  codepipeline_bucket_name = "${var.name_prefix_region}-s3-codepipeline"

  topic_name                 = "${var.name_prefix}-topic-notification"
  chatbot_role_name          = "${var.name_prefix}-role-chatbot"
  chatbot_policy_name        = "${var.name_prefix}-policy-chatbot"
  chatbot_configuration_name = "${var.name_prefix}-chatbot-configuration"

  log_bucket_name = "${var.name_prefix_region}-s3-logs"
  cloudtrail_name = "${var.name_prefix}-cloudtrail"
}

variable "slack_channel_id" {
  description = "The id of the slack channel"
  type        = string
}

variable "slack_workspace_id" {
  description = "The id of the slack workspace"
  type        = string
}

variable "logging_level" {
  description = "The level of the logging ERROR, INFO or NONE"
  type        = string
  default     = "NONE"
}

variable "is_multi_region_trail" {
  description = "Whether the trail is created in all regions or just the region where it is created."
  type        = bool
  default     = true
}

variable "enable_logging" {
  description = "Enable logging for the trail."
  type        = bool
  default     = true
}
