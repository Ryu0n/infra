resource "aws_ecs_task_definition" "this" {
  for_each                 = var.task_defs
  family                   = each.key
  task_role_arn            = each.value.task_role_arn
  execution_role_arn       = each.value.execution_role_arn
  network_mode             = each.value.network_mode
  cpu                      = each.value.cpu
  memory                   = each.value.memory
  requires_compatibilities = each.value.requires_compatibilities
  container_definitions    = jsonencode(each.value.container_definitions)
}
