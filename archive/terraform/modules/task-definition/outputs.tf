output "ecs_task_definition_arns" {
  description = "The ARNs of the created ECS task definitions"
  value       = { for key, def in aws_ecs_task_definition.this : key => def.arn }
}
