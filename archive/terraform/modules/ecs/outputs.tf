output "ecs_cluster_id" {
  description = "The ID of the ECS Cluster"
  value       = module.ecs.cluster_id
}

output "ecs_cluster_arn" {
  description = "The ARN of the ECS Cluster"
  value       = module.ecs.cluster_arn
}

output "ecs_cluster_name" {
  description = "The name of the ECS Cluster"
  value       = module.ecs.cluster_name
}

output "ecs_cluster_capacity_providers" {
  description = "The capacity providers associated with the ECS Cluster"
  value       = module.ecs.cluster_capacity_providers
}

output "task_definition_arns" {
  description = "The ARNs of the ECS Task Definitions"
  value       = [for td in aws_ecs_task_definition.this : td.arn]
}
