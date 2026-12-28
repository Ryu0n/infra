module "ecs" {
  source  = "terraform-aws-modules/ecs/aws"
  version = "6.7.0"

  cluster_name                       = var.cluster_name
  default_capacity_provider_strategy = var.default_capacity_provider_strategy
  services                           = var.services

  tags = var.tags
}

resource "aws_iam_role" "ecs_task_execution_role" {
  count = length(var.definitions) > 0 ? 1 : 0
  name  = "${var.cluster_name}-ecs-task-execution-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "ecs_task_execution_role" {
  count      = length(var.definitions) > 0 ? 1 : 0
  role       = aws_iam_role.ecs_task_execution_role[0].name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_ecs_task_definition" "this" {
  depends_on = [aws_iam_role.ecs_task_execution_role]

  count                    = length(var.definitions) > 0 ? length(var.definitions) : 0
  family                   = var.definitions[count.index].family
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = var.definitions[count.index].cpu
  memory                   = var.definitions[count.index].memory

  execution_role_arn = aws_iam_role.ecs_task_execution_role[0].arn

  container_definitions = jsonencode(var.definitions[count.index].container_definitions)

  runtime_platform {
    operating_system_family = var.definitions[count.index].runtime_platform.operating_system_family
    cpu_architecture        = var.definitions[count.index].runtime_platform.cpu_architecture
  }

  tags = var.tags

  lifecycle {
    create_before_destroy = true
  }
}
