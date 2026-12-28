# SNS topic
variable "topic_name" {
  description = "The name of the SNS topic"
  type        = string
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

variable "chatbot_iam_role_name" {
  description = "The name of the chatbot iam role"
  type        = string
}
variable "chatbot_iam_policy_name" {
  description = "The name of the chatbot iam role"
  type        = string
}

variable "configuration_name" {
  description = "The name of the configuration"
  type        = string
}
