output "codebuild_project_name" {
  description = "생성된 AWS CodeBuild 프로젝트의 이름"
  value       = aws_codebuild_project.project[*].name
}

output "codebuild_webhook_url" {
  description = "생성된 웹훅의 Payload URL"
  value       = aws_codebuild_webhook.webhook[*].payload_url
  sensitive   = true
}
