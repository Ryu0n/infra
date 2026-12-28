variable "env" {
  description = "The environment name (e.g. dev, stg, prd)"
  type        = string
  default     = "dev"
}

variable "service_name" {
  description = "The name of the service"
  type        = string
}

variable "name_prefix" {
  description = "The name prefix"
  type        = string
}

variable "name_prefix_region" {
  description = "The regional name prefix"
  type        = string
}

variable "vpc_id" {
  description = "The AWS VPC id"
  type        = string
}

variable "private_subnet_ids" {
  description = "The AWS Private subnet ids"
  type        = list(string)
}

variable "is_internal_api" {
  description = "Is the internal api service?"
  type        = bool
  default     = false
}

locals {
  doppler_policy_name          = "${var.name_prefix}-policy-doppler-integration"
  ecs_task_role_name           = "${var.name_prefix}-role-ecs-task"
  ecs_task_policy_name         = "${var.name_prefix}-policy-ecs-task"
  ecs_task_execution_role_name = "${var.name_prefix}-role-ecs-task-execution"
  eventbridge_role_name        = "${var.name_prefix}-role-eventbridge"
  eventbridge_policy_name      = "${var.name_prefix}-policy-eventbridge"
  stepfunctions_role_name      = "${var.name_prefix}-role-stepfunctions"
  stepfunctions_policy_name    = "${var.name_prefix}-policy-stepfunctions"
}

## ACM
variable "domain_name" {
  description = "The domain name for the ACM certificate"
  type        = string
}

variable "zone_id" {
  description = "The Route 53 Hosted Zone ID"
  type        = string
}

## LB
locals {
  api_host_name          = var.env == "prd" ? "api.${var.domain_name}" : "${var.env}.api.${var.domain_name}"
  internal_domain_name   = "internal.example.com"
  internal_api_host_name = "${var.service_name}.api.${local.internal_domain_name}"
  target_group_name      = "${var.name_prefix_region}-tg-api"
}

variable "lb_service_tag" {
  description = "The ELB tag values to select."
  type        = string
  default     = null
}

variable "priority" {
  description = "Priority of LB listener rule"
  type        = number
}

## ECR & ECS
locals {
  repository_name        = "${var.name_prefix_region}-ecr-be"
  cluster_name           = "${var.name_prefix_region}-ecs-cluster"
  ecs_service_name       = "${var.name_prefix_region}-api"
  ecs_consumer_name      = "${var.name_prefix_region}-consumer"
  security_group_name    = "${var.name_prefix_region}-sg-api"
  api_task_def_name      = "${var.name_prefix_region}-task-def-api"
  consumer_task_def_name = "${var.name_prefix_region}-task-def-consumer"
  workflow_task_def_name = "${var.name_prefix_region}-task-def-workflow"
  state_machine_name     = "${var.name_prefix_region}-sfn"
  prometheus_job_name    = "${var.env}-${var.service_name}"

  ssm_parameter_prefix = var.ssm_parameter_prefix == null ? "${var.service_name}/${var.env}" : var.ssm_parameter_prefix

  enable_autoscaling          = var.env == "prd" ? var.enable_autoscaling : true
  enable_consumer_autoscaling = var.env == "prd" ? var.enable_consumer_autoscaling : true
  workingtime_autoscaling_scheduled_actions = {
    "scale_down_after_workingtime" = {
      name         = "scale_down_after_workingtime"
      min_capacity = 0
      max_capacity = 0
      schedule     = "cron(0 21 ? * MON-FRI *)" # 업무시간 외, 오후 9시 (21:00)부터
      start_time   = null
      end_time     = null
      timezone     = "Asia/Seoul"
    }
    "scale_up_before_workingtime" = {
      name         = "scale_up_before_workingtime"
      min_capacity = var.autoscaling_min_capacity
      max_capacity = var.autoscaling_max_capacity
      schedule     = "cron(0 8 ? * MON-FRI *)" # 업무시간 전에, 오전 8시 (08:00)
      start_time   = null
      end_time     = null
      timezone     = "Asia/Seoul"
    }
  }
}

variable "enable_autoscaling" {
  description = "Is enable autoscaling?"
  type        = bool
  default     = false
}

variable "enable_consumer_autoscaling" {
  description = "Is enable consumer autoscaling?"
  type        = bool
  default     = false
}

variable "autoscaling_min_capacity" {
  description = "Minimum number of tasks to run in your service"
  type        = number
  default     = 1
}

variable "autoscaling_max_capacity" {
  description = "Maximum number of tasks to run in your service"
  type        = number
  default     = 10
}

variable "consumer_autoscaling_min_capacity" {
  description = "Minimum number of tasks to run in your consumer service"
  type        = number
  default     = 1
}

variable "consumer_autoscaling_max_capacity" {
  description = "Maximum number of tasks to run in your consumer service"
  type        = number
  default     = 10
}

variable "autoscaling_scheduled_actions" {
  description = "Map of autoscaling scheduled actions to create for the service"
  type        = any
  default     = {}
}

variable "consumer_autoscaling_scheduled_actions" {
  description = "Map of autoscaling scheduled actions to create for the consumer service"
  type        = any
  default     = {}
}

variable "autoscaling_policies" {
  description = "Map of autoscaling policies to create for the service"
  type        = any
  default = {
    cpu = {
      policy_type = "TargetTrackingScaling"

      target_tracking_scaling_policy_configuration = {
        predefined_metric_specification = {
          predefined_metric_type = "ECSServiceAverageCPUUtilization"
        }
      }
    }
    memory = {
      policy_type = "TargetTrackingScaling"

      target_tracking_scaling_policy_configuration = {
        predefined_metric_specification = {
          predefined_metric_type = "ECSServiceAverageMemoryUtilization"
        }
      }
    }
  }
}

variable "consumer_autoscaling_policies" {
  description = "Map of autoscaling policies to create for the service"
  type        = any
  default     = {}
}

variable "create_consumer" {
  description = "Is create consumer for ecs service?"
  type        = bool
  default     = false
}

variable "ssm_parameter_prefix" {
  description = "The prefix for ssm parameter"
  type        = string
  default     = null
}

variable "repository_image_tag_mutability" {
  description = "repository image tag mutability option"
  type        = string
  default     = "MUTABLE"
}

variable "repository_lifecycle_rules" {
  description = "Repository lifecycle rules"
  type        = any
  default = [
    {
      rulePriority = 1
      description  = "Keep last 5 images"
      selection = {
        tagStatus   = "any"
        countType   = "imageCountMoreThan"
        countNumber = 5
      }
      action = {
        type = "expire"
      }
    }
  ]
}

variable "container_insights" {
  description = "container insights"
  type        = string
  default     = "enabled"
}

variable "fargate_weight" {
  description = "fargate capacity weight"
  type        = number
  default     = 100
}

variable "fargate_spot_weight" {
  description = "fargate spot capacity weight"
  type        = number
  default     = 0
}

# Task definition
variable "api_cpu" {
  description = "The number of CPU units used by the task."
  type        = number
  default     = 512
}

variable "api_memory" {
  description = "The amount of memory (in MiB) used by the task."
  type        = number
  default     = 1024
}

variable "api_port_mappings" {
  description = "The port mappings for the API container."
  type = list(object({
    containerPort = number
  }))
  default = [
    {
      containerPort = 80
    }
  ]
}

variable "api_environment" {
  description = "The environment variables to pass to the container."
  type = list(object({
    name  = string
    value = string
  }))
}

variable "api_command" {
  description = "The command that is passed to the container"
  type        = list(string)
  default     = ["gunicorn", "-c", "gunicorn.conf.py"]
}

variable "consumer_cpu" {
  description = "The number of CPU units used by the task."
  type        = number
  default     = 256
}

variable "consumer_memory" {
  description = "The amount of memory (in MiB) used by the task."
  type        = number
  default     = 512
}

variable "consumer_port_mappings" {
  description = "The port mappings for the consumer container."
  type = list(object({
    containerPort = number
  }))
  default = []
}

variable "consumer_environment" {
  description = "The environment variables to pass to the container."
  type = list(object({
    name  = string
    value = string
  }))
  default = []
}

variable "consumer_command" {
  description = "The command that is passed to the container"
  type        = list(string)
  default     = ["python3", "run_consumer.py"]
}

locals {
  otel_collector = {
    readonly_root_filesystem  = false
    enable_cloudwatch_logging = false
    name                      = "otel-collector"
    cpu                       = 0
    memory                    = null
    essential                 = true
    image                     = "123456789012.dkr.ecr.ap-northeast-2.amazonaws.com/ecr-public/aws-observability/aws-otel-collector"
    secrets = [
      {
        name      = "AOT_CONFIG_CONTENT",
        valueFrom = "/${local.ssm_parameter_prefix}/OTEL_COLLECTOR_CONFIG"
      }
    ]
    user = "0"
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-create-group  = "true"
        awslogs-group         = "/ecs/ecs-aws-otel-sidecar-collector"
        awslogs-region        = "ap-northeast-2"
        awslogs-stream-prefix = "ecs"
      }
    }
    healthCheck = {
      command     = ["/healthcheck"]
      interval    = 5
      timeout     = 6
      retries     = 5
      startPeriod = 1
    }
  }

  otel_collector_workflow = {
    readonly_root_filesystem  = false
    enable_cloudwatch_logging = false
    name                      = "otel-collector"
    cpu                       = 0
    memory                    = null
    essential                 = true
    image                     = "123456789012.dkr.ecr.ap-northeast-2.amazonaws.com/ecr-public/aws-observability/aws-otel-collector"
    secrets = [
      {
        name      = "AOT_CONFIG_CONTENT",
        valueFrom = "/${local.ssm_parameter_prefix}/OTEL_COLLECTOR_CONFIG_WORKFLOW"
      }
    ]
    user = "0"
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-create-group  = "true"
        awslogs-group         = "/ecs/ecs-aws-otel-sidecar-collector"
        awslogs-region        = "ap-northeast-2"
        awslogs-stream-prefix = "ecs"
      }
    }
    healthCheck = {
      command     = ["/healthcheck"]
      interval    = 5
      timeout     = 6
      retries     = 5
      startPeriod = 1
    }
  }

  firelens_container = {
    readonly_root_filesystem  = false
    enable_cloudwatch_logging = false
    name                      = "log-router"
    cpu                       = 0
    memoryReservation         = 50
    essential                 = true
    image                     = "123456789012.dkr.ecr.ap-northeast-2.amazonaws.com/prd-apn2-peer-ecr-fluent-bit:latest"
    environment = [
      {
        "name"  = "LOKI_HOST",
        "value" = "loki.internal.example.com"
      },
      {
        "name"  = "LOKI_PORT",
        "value" = "443"
      },
      {
        "name"  = "SVC_NAME",
        "value" = var.service_name
      },
      {
        "name"  = "ENV",
        "value" = var.env
      }
    ]
    user = "0"
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = "/ecs/ecs-aws-firelens-sidecar-container"
        awslogs-create-group  = "true"
        awslogs-region        = "ap-northeast-2"
        awslogs-stream-prefix = "firelens"
      }
    }
    firelensConfiguration = {
      type = "fluentbit"
      options = {
        enable-ecs-log-metadata = "true"
        config-file-type        = "file"
        config-file-value       = "/fluent-bit/etc/example-fluent-bit.conf"
      }
    }
  }
}

# VPC Endpoint
locals {
  http_security_group_name = "${var.name_prefix_region}-sg-http"
  vpce_service_name_list   = ["ecr.api", "ecr.dkr", "logs", "ecs", "ecs-agent", "ecs-telemetry"]
}

variable "create_vpce" {
  description = "Is create vpc endpoint for ecs service?"
  type        = bool
  default     = true
}
