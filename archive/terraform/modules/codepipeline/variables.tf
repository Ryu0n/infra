variable "name_prefix_region" {
  description = "name prefix"
  type        = string
}

locals {
  codepipeline_name = "${var.name_prefix_region}-codepipeline"
  codebuild_name    = "${var.name_prefix_region}-codebuild"
  notification_name = "${var.name_prefix_region}-codestar-codepipeline-notification-rule"
}

variable "pipeline_role_arn" {
  description = "The arn of the CodePipeline role"
  type        = string
}

variable "pipeline_bucket_name" {
  description = "The name of the CodePipeline artifact store bucket"
  type        = string
}

variable "github_repository" {
  description = "The GitHub repository in the format 'owner/repo'"
  type        = string
}

variable "github_branch" {
  description = "The name of the branch in the GitHub repository"
  type        = string
  default     = "main"
}

variable "source_output_artifact_format" {
  description = "The format of source output artifact"
  type        = string
  default     = "CODE_ZIP"
}

# Build
variable "codebuild_role_arn" {
  description = "The arn of the CodeBuild role"
  type        = string
}

variable "buildspec_path" {
  description = "Path to the buildspec file"
  type        = string
  default     = "buildspec/buildspec.yml"
}

variable "environment_variables" {
  description = "List of environment variables for the CodeBuild project"
  type = list(object({
    name : string
    value : string
  }))

  default = [
    {
      name  = "CODEARTIFACT_DOMAIN"
      value = "example-py"
    },
    {
      name  = "CODEARTIFACT_DOMAIN_OWNER"
      value = "123456789012"
    },
    {
      name  = "CODEARTIFACT_REGION"
      value = "ap-northeast-1"
    }
  ]
}

variable "build_timeout" {
  description = "Timeout for codebuild"
  type        = number
  default     = 5
}

# Deploy
variable "ecs_cluster_name" {
  description = "The name of the ECS cluster for deployment"
  type        = string
}

variable "ecs_service_names" {
  description = "The name of the ECS service for deployment"
  type        = list(string)
}

# Notification
variable "notification_event_type_ids" {
  description = "The list of the notification event type ids"
  type        = list(string)
  default = [
    "codepipeline-pipeline-stage-execution-failed",
    "codepipeline-pipeline-pipeline-execution-failed",
    "codepipeline-pipeline-pipeline-execution-canceled",
    "codepipeline-pipeline-pipeline-execution-started",
    "codepipeline-pipeline-pipeline-execution-resumed",
    "codepipeline-pipeline-pipeline-execution-succeeded",
    "codepipeline-pipeline-pipeline-execution-superseded"
  ]
}

variable "notification_target_address" {
  description = "The arn of the notification target"
  type        = string
}

variable "notification_target_type" {
  description = "The type of the notification target"
  type        = string
  default     = "AWSChatbotSlack"
}

variable "deploy_timeout" {
  description = "Timeout for codedeploy"
  type        = number
  default     = 15
}
