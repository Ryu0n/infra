output "iam_role_policy_attachment_doppler" {
  description = "The policy attachment for Doppler IAM role"
  value       = aws_iam_role_policy_attachment.doppler.id
}

output "iam_policy_doppler" {
  description = "The ARN of the Doppler IAM policy"
  value       = aws_iam_policy.doppler.arn
}

output "iam_role_ecs_task_arn" {
  description = "The ARN of the ECS task role"
  value       = aws_iam_role.ecs_task.arn
}

output "iam_role_ecs_task_execution_arn" {
  description = "The ARN of the ECS task execution role"
  value       = aws_iam_role.ecs_task_execution.arn
}

output "iam_policy_ecs_task" {
  description = "The ARN of the ECS task IAM policy"
  value       = aws_iam_policy.ecs_task.arn
}

output "iam_role_eventbridge_arn" {
  description = "The ARN of the EventBridge role"
  value       = aws_iam_role.eventbridge.arn
}

output "iam_policy_eventbridge" {
  description = "The ARN of the EventBridge IAM policy"
  value       = aws_iam_policy.eventbridge.arn
}

output "iam_role_stepfunctions_arn" {
  description = "The ARN of the StepFunctions role"
  value       = aws_iam_role.stepfunctions.arn
}

output "iam_policy_stepfunctions" {
  description = "The ARN of the StepFunctions IAM policy"
  value       = aws_iam_policy.stepfunctions.arn
}

output "iam_policy_document_doppler" {
  description = "The JSON of the Doppler policy document"
  value       = data.aws_iam_policy_document.doppler.json
}

output "iam_policy_document_ecs_task" {
  description = "The JSON of the ECS task policy document"
  value       = data.aws_iam_policy_document.ecs_task.json
}

output "iam_policy_document_eventbridge" {
  description = "The JSON of the EventBridge policy document"
  value       = data.aws_iam_policy_document.eventbridge.json
}

output "iam_policy_document_stepfunctions" {
  description = "The JSON of the StepFunctions policy document"
  value       = data.aws_iam_policy_document.stepfunctions.json
}

output "lb_target_group_api_arn" {
  description = "The ARN of the API load balancer target group"
  value       = aws_lb_target_group.api.arn
}

output "lb_listener_rule_api_id" {
  description = "The ID of the API load balancer listener rule"
  value       = aws_lb_listener_rule.api.id
}

output "lb_listener_certificate_api_arn" {
  description = "The ARN of the API load balancer listener certificate"
  value       = aws_lb_listener_certificate.api.certificate_arn
}

output "ecr_repository_arn" {
  description = "The ARN of the ECR repository"
  value       = module.ecr.repository_arn
}

output "ecs_cluster_id" {
  description = "The ID of the ECS cluster"
  value       = module.ecs.cluster_id
}

output "ecs_cluster_name" {
  description = "The Name of the ECS cluster"
  value       = module.ecs.cluster_name
}

output "ecs_services" {
  description = "The ECS service Names"
  value       = module.ecs.services
}

output "ecs_service_names" {
  description = "The ECS service Names"
  value       = keys(module.ecs.services)
}

output "ecs_task_definition_arn" {
  description = "The ARN of the ECS task definition"
  value       = aws_ecs_task_definition.api.arn
}

output "security_group_http_id" {
  description = "The ID of the VPC endpoint security group"
  value       = aws_security_group.http.id
}

output "vpc_endpoint_ecs_ids" {
  description = "The IDs of the ECS VPC endpoints"
  value       = [for vpce in aws_vpc_endpoint.ecs : vpce.id]
}

output "acm_certificate_arn" {
  description = "The ARN of the ACM certificate"
  value       = module.acm.acm_certificate_arn
}

output "route53_records_fqdns" {
  description = "The FQDNs for the Route 53 records"
  value       = module.route53_records.validation_route53_record_fqdns
}
