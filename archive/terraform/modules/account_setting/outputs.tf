output "cloudtrail_arn" {
  description = "The ARN of the CloudTrail."
  value       = aws_cloudtrail.this.arn
}

output "s3_bucket_codepipeline_arn" {
  description = "The ARN of the CodePipeline S3 bucket"
  value       = aws_s3_bucket.codepipeline.arn
}

output "s3_bucket_codepipeline_name" {
  description = "The name of the CodePipeline S3 bucket"
  value       = aws_s3_bucket.codepipeline.bucket
}

output "s3_bucket_log_name" {
  description = "The name of the S3 bucket where CloudTrail logs are stored."
  value       = aws_s3_bucket.logs.bucket
}

output "iam_role_doppler_arn" {
  description = "The ARN of the Doppler integration IAM role"
  value       = aws_iam_role.doppler.arn
}

output "iam_role_github_actions_name" {
  description = "The ARN of the GitHub Actions IAM role"
  value       = aws_iam_role.github_actions.name
}

output "iam_policy_github_actions_name" {
  description = "The ARN of the GitHub Actions IAM policy"
  value       = aws_iam_policy.github_actions.name
}

output "iam_role_telemetry_arn" {
  description = "The ARN of the Telemetry IAM role"
  value       = aws_iam_role.telemetry.arn
}

output "iam_policy_telemetry_arn" {
  description = "The ARN of the Telemetry IAM policy"
  value       = aws_iam_role.telemetry.arn
}

output "iam_role_codebuild_arn" {
  description = "The ARN of the CodeBuild IAM role"
  value       = aws_iam_role.codebuild.arn
}

output "iam_policy_codebuild_arn" {
  description = "The ARN of the CodeBuild IAM policy"
  value       = aws_iam_policy.codebuild.arn
}

output "iam_role_codepipeline_arn" {
  description = "The ARN of the CodePipeline IAM role"
  value       = aws_iam_role.codepipeline.arn
}

output "iam_policy_codepipeline_arn" {
  description = "The ARN of the CodePipeline IAM policy"
  value       = aws_iam_policy.codepipeline.arn
}

output "sns_topic_arn" {
  description = "The ARN of the SNS topic"
  value       = aws_sns_topic.this.arn
}

output "sns_topic_name" {
  description = "The name of the SNS topic"
  value       = aws_sns_topic.this.name
}

output "iam_role_chatbot_arn" {
  description = "The ARN of the Chatbot IAM role"
  value       = aws_iam_role.chatbot.arn
}

output "iam_policy_chatbot_arn" {
  description = "The ARN of the Chatbot IAM policy"
  value       = aws_iam_policy.chatbot.arn
}

output "chatbot_slack_channel_configuration_arn" {
  description = "The ARN of the Chatbot Slack channel configuration"
  value       = aws_chatbot_slack_channel_configuration.this.chat_configuration_arn
}

output "iam_policy_document_telemetry" {
  description = "The JSON of the Telemetry policy document"
  value       = data.aws_iam_policy_document.telemetry.json
}

output "iam_policy_document_codebuild" {
  description = "The JSON of the CodeBuild policy document"
  value       = data.aws_iam_policy_document.codebuild.json
}

output "iam_policy_document_codepipeline" {
  description = "The JSON of the CodePipeline policy document"
  value       = data.aws_iam_policy_document.codepipeline.json
}

output "iam_policy_document_sns" {
  description = "The JSON of the SNS policy document"
  value       = data.aws_iam_policy_document.sns.json
}

output "iam_policy_document_chatbot" {
  description = "The JSON of the Chatbot policy document"
  value       = data.aws_iam_policy_document.chatbot.json
}
