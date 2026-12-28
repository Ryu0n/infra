data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_iam_roles" "doppler" {
  name_regex = ".*role-doppler.*"
}

resource "aws_iam_role_policy_attachment" "doppler" {
  role       = tolist(data.aws_iam_roles.doppler.names)[0]
  policy_arn = aws_iam_policy.doppler.arn
}

resource "aws_iam_policy" "doppler" {
  name        = local.doppler_policy_name
  name_prefix = null
  path        = "/"
  description = "doppler integration"

  policy = data.aws_iam_policy_document.doppler.json

  tags = {
    Name = local.doppler_policy_name
    Role = "doppler"
  }
}

data "aws_iam_policy_document" "doppler" {
  statement {
    effect = "Allow"
    actions = [
      "ssm:PutParameter",
      "ssm:LabelParameterVersion",
      "ssm:DeleteParameter",
      "ssm:RemoveTagsFromResource",
      "ssm:GetParameterHistory",
      "ssm:AddTagsToResource",
      "ssm:GetParametersByPath",
      "ssm:GetParameters",
      "ssm:GetParameter",
      "ssm:DeleteParameters"
    ]
    resources = [
      "arn:aws:ssm:*:${data.aws_caller_identity.current.account_id}:parameter/${var.service_name}*"
    ]
  }
}

resource "aws_iam_role" "ecs_task" {
  name = local.ecs_task_role_name

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ecs-tasks.amazonaws.com"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}
EOF

  tags = {
    Name = local.ecs_task_role_name
    Role = "ecs-task"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "ecs_task" {
  role_name = aws_iam_role.ecs_task.name
  policy_arns = [
    aws_iam_policy.ecs_task.arn,
    aws_iam_policy.stepfunctions.arn,
    "arn:aws:iam::aws:policy/service-role/AmazonEC2ContainerServiceRole"
  ]
}

data "aws_iam_policy_document" "ecs_task" {
  statement {
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "lambda:InvokeFunction",
      "cloudfront:CreateInvalidation",
      "s3:Get*",
      "s3:List*",
      "s3:Put*",
      "s3:DeleteObject",
      "s3-object-lambda:*",
      "ecs:TagResource",
      "sqs:*",
      "dynamodb:Query",
      "dynamodb:GetItem"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "ssm:Get*",
      "ssm:Describe*",
      "ssm:List*"
    ]
    resources = [
      "arn:aws:ssm:*:${data.aws_caller_identity.current.account_id}:parameter/${local.ssm_parameter_prefix}*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "s3:*"
    ]
    resources = [
      "arn:aws:s3:::${var.name_prefix_region}*",
      "arn:aws:s3:::${var.name_prefix_region}*/*"
    ]
  }
}

resource "aws_iam_policy" "ecs_task" {
  name        = local.ecs_task_policy_name
  name_prefix = null
  path        = "/"
  description = "ecs task"

  policy = data.aws_iam_policy_document.ecs_task.json
  tags = {
    Name = local.ecs_task_policy_name
    Role = "ecs-task"
  }
}

resource "aws_iam_role" "ecs_task_execution" {
  name = local.ecs_task_execution_role_name

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "ecs-tasks.amazonaws.com"
      },
      "Action": "sts:AssumeRole",
      "Condition": {}
    }
  ]
}
EOF

  tags = {
    Name = local.ecs_task_execution_role_name
    Role = "ecs-task-execution"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "ecs_task_execution" {
  role_name = aws_iam_role.ecs_task_execution.name
  policy_arns = [
    aws_iam_policy.ecs_task.arn,
    "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy",
    "arn:aws:iam::aws:policy/AmazonSQSFullAccess",
    "arn:aws:iam::aws:policy/SecretsManagerReadWrite"
  ]
}

provider "aws" {
  alias  = "peer"
  region = "ap-northeast-2"
  assume_role {
    role_arn = "arn:aws:iam::123456789012:role/all-peer-role-devops"
  }
}

module "acm" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 5.0"

  domain_name = var.domain_name

  subject_alternative_names = var.is_internal_api ? [
    "*.${var.domain_name}"
    ] : [
    "*.cdn.${var.domain_name}",
    "*.api.${var.domain_name}",
    "*.${var.domain_name}"
  ]
  validation_method = "DNS"

  create_route53_records  = false
  validation_record_fqdns = module.route53_records.validation_route53_record_fqdns
}

module "route53_records" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 5.0"

  providers = {
    aws = aws.peer
  }

  create_certificate          = false
  create_route53_records_only = true

  validation_method = "DNS"

  distinct_domain_names = module.acm.distinct_domain_names
  zone_id               = var.zone_id

  acm_certificate_domain_validation_options = module.acm.acm_certificate_domain_validation_options
}

data "aws_lb" "alb" {
  tags = {
    Env     = var.env
    Service = var.lb_service_tag == null ? var.service_name : var.lb_service_tag
    Role    = var.is_internal_api ? "internal" : "internet-facing"
  }
}

data "aws_lb_listener" "https" {
  load_balancer_arn = data.aws_lb.alb.arn
  port              = 443
}

resource "aws_route53_record" "api" {
  provider = aws.peer

  zone_id = var.zone_id
  name    = var.is_internal_api ? local.internal_api_host_name : local.api_host_name
  type    = "A"

  alias {
    name                   = data.aws_lb.alb.dns_name
    zone_id                = data.aws_lb.alb.zone_id
    evaluate_target_health = false
  }
}

resource "aws_lb_target_group" "api" {
  name        = local.target_group_name
  port        = 80
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path = "/health-check"
  }

  tags = {
    Name = local.target_group_name
    Role = "api"
  }
}

resource "aws_lb_listener_rule" "api" {
  listener_arn = data.aws_lb_listener.https.arn
  priority     = var.priority

  action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.api.arn
  }

  condition {
    host_header {
      values = var.is_internal_api ? [local.internal_api_host_name] : [local.api_host_name]
    }
  }

  tags = {
    Name = local.target_group_name
    Role = "api"
  }
}

resource "aws_lb_listener_certificate" "api" {
  listener_arn    = data.aws_lb_listener.https.arn
  certificate_arn = module.acm.acm_certificate_arn
}

module "ecr" {
  source  = "terraform-aws-modules/ecr/aws"
  version = "~> 2.2"

  repository_name                 = local.repository_name
  repository_image_tag_mutability = var.repository_image_tag_mutability
  repository_lifecycle_policy = jsonencode({
    rules = var.repository_lifecycle_rules
  })
  tags = {
    Name = local.repository_name
    Role = "be"
  }
}

module "ecs" {
  source  = "terraform-aws-modules/ecs/aws"
  version = "~> 5.12.0"

  cluster_name                     = local.cluster_name
  cluster_service_connect_defaults = {}

  create_cloudwatch_log_group = false

  cluster_settings = {
    "name" : "containerInsights",
    "value" : var.container_insights
  }

  cluster_tags = {
    "Name" = local.cluster_name
    "Role" = "cluster"
  }

  fargate_capacity_providers = {
    FARGATE = {
      default_capacity_provider_strategy = {
        weight = var.fargate_weight
      }
    }
    FARGATE_SPOT = {
      default_capacity_provider_strategy = {
        weight = var.fargate_spot_weight
      }
    }
  }

  services = merge(
    {
      "${local.ecs_service_name}" = {
        service_tags = {
          "Name" = local.ecs_service_name
          "Role" = "api"
        }
        enable_autoscaling            = local.enable_autoscaling
        autoscaling_min_capacity      = var.autoscaling_min_capacity
        autoscaling_max_capacity      = var.autoscaling_max_capacity
        autoscaling_policies          = var.autoscaling_policies
        autoscaling_scheduled_actions = var.autoscaling_scheduled_actions != {} ? var.autoscaling_scheduled_actions : (var.env == "prd" ? {} : local.workingtime_autoscaling_scheduled_actions)
        propagate_tags                = "TASK_DEFINITION"

        create_cloudwatch_log_group = false
        network_mode                = "awsvpc"
        launch_type                 = "FARGATE"
        capacity_provider_strategy = [
          {
            capacity_provider = "FARGATE_SPOT"
            weight            = var.fargate_spot_weight
          },
          {
            capacity_provider = "FARGATE"
            weight            = var.fargate_weight
          }
        ]
        deployment_circuit_breaker = {
          enable   = false
          rollback = false
        }
        deployment_controller = {
          type = "ECS"
        }

        create_iam_role           = false
        create_task_exec_iam_role = false
        create_task_exec_policy   = false
        create_tasks_iam_role     = false

        assign_public_ip       = false
        create_task_definition = false
        task_definition_arn    = aws_ecs_task_definition.api.arn_without_revision

        load_balancer = {
          service = {
            target_group_arn = aws_lb_target_group.api.arn
            container_name   = "api"
            container_port   = 80
          }
        }

        subnet_ids = var.private_subnet_ids

        create_security_group = true
        security_group_name   = local.security_group_name
        security_group_rules = {
          alb_ingress_80 = {
            type        = "ingress"
            from_port   = 80
            to_port     = 80
            protocol    = "tcp"
            description = "Service port"
            cidr_blocks = ["0.0.0.0/0"]
          }
          alb_ingress_443 = {
            type        = "ingress"
            from_port   = 443
            to_port     = 443
            protocol    = "tcp"
            description = "Service port"
            cidr_blocks = ["0.0.0.0/0"]
          }
          egress_all = {
            type        = "egress"
            from_port   = 0
            to_port     = 0
            protocol    = "-1"
            cidr_blocks = ["0.0.0.0/0"]
          }
        }
      }
    },
    var.create_consumer ? {
      "${local.ecs_consumer_name}" = {
        service_tags = {
          "Name" = local.ecs_consumer_name
          "Role" = "consumer"
        }
        enable_autoscaling            = local.enable_consumer_autoscaling
        autoscaling_min_capacity      = var.consumer_autoscaling_min_capacity
        autoscaling_max_capacity      = var.consumer_autoscaling_max_capacity
        autoscaling_policies          = var.consumer_autoscaling_policies
        autoscaling_scheduled_actions = var.autoscaling_scheduled_actions != {} ? var.consumer_autoscaling_scheduled_actions : (var.env == "prd" ? {} : local.workingtime_autoscaling_scheduled_actions)
        propagate_tags                = "TASK_DEFINITION"

        create_cloudwatch_log_group = false
        network_mode                = "awsvpc"
        launch_type                 = "FARGATE"
        capacity_provider_strategy = [
          {
            capacity_provider = "FARGATE_SPOT"
            weight            = var.fargate_spot_weight
          },
          {
            capacity_provider = "FARGATE"
            weight            = var.fargate_weight
          }
        ]
        deployment_circuit_breaker = {
          enable   = false
          rollback = false
        }
        deployment_controller = {
          type = "ECS"
        }

        create_iam_role           = false
        create_task_exec_iam_role = false
        create_task_exec_policy   = false
        create_tasks_iam_role     = false

        assign_public_ip       = false
        create_task_definition = false
        task_definition_arn    = aws_ecs_task_definition.consumer[0].arn_without_revision

        subnet_ids = var.private_subnet_ids

        create_security_group = true
        security_group_name   = local.security_group_name
        security_group_rules = {
          alb_ingress_80 = {
            type        = "ingress"
            from_port   = 80
            to_port     = 80
            protocol    = "tcp"
            description = "Service port"
            cidr_blocks = ["0.0.0.0/0"]
          }
          alb_ingress_443 = {
            type        = "ingress"
            from_port   = 443
            to_port     = 443
            protocol    = "tcp"
            description = "Service port"
            cidr_blocks = ["0.0.0.0/0"]
          }
          egress_all = {
            type        = "egress"
            from_port   = 0
            to_port     = 0
            protocol    = "-1"
            cidr_blocks = ["0.0.0.0/0"]
          }
        }
      }
    } : {}
  )
}

resource "aws_ssm_parameter" "otel_config" {
  name  = "/${local.ssm_parameter_prefix}/OTEL_COLLECTOR_CONFIG"
  type  = "String"
  value = <<EOF
extensions:
  health_check:

receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318
  prometheus:
    config:
      global:
        scrape_interval: 15s
        scrape_timeout: 10s
      scrape_configs:
        - job_name: "otel-collector"
          static_configs:
            - targets: [localhost:8888]
        - job_name: "${local.prometheus_job_name}"
          static_configs:
            - targets: [localhost:80]
          relabel_configs:
            - source_labels: [job]
              regex: '([^-.]+)-(.+)'
              target_label: 'env'
              replacement: '$1'
            - source_labels: [job]
              regex: '([^-.]+)-(.+)'
              target_label: 'service'
              replacement: '$2'
  awsecscontainermetrics:
    collection_interval: 20s

processors:
  batch/traces:
    timeout: 0s
    send_batch_max_size: 10000
  filter:
    metrics:
      include:
        match_type: regexp
        metric_names:
          - .*memory.reserved
          - .*memory.utilized
          - .*cpu.reserved
          - .*cpu.utilized
          - .*cpu.cores
          - ecs.task.network.rate.rx
          - ecs.task.network.rate.tx
          - ecs.task.storage.read_bytes
          - ecs.task.storage.write_bytes
  resource:
    attributes:
      - key: aws.ecs.container.image.id
        action: delete
      - key: aws.ecs.launchtype
        action: delete
      - key: aws.ecs.task.arn
        action: delete
      - key: aws.ecs.task.version
        action: delete
      - key: cloud.availability.zone
        action: delete
      - key: cloud.region
        action: delete

exporters:
  otlphttp:
    traces_endpoint: https://tempo.internal.example.com/v1/traces
    tls:
      insecure: true
  prometheusremotewrite:
    endpoint: https://prometheus.internal.example.com/api/v1/write
    resource_to_telemetry_conversion:
      enabled: true

service:
  extensions: [health_check]
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch/traces]
      exporters: [otlphttp]
    metrics:
      receivers: [prometheus]
      exporters: [prometheusremotewrite]
    metrics/ecs:
      receivers: [awsecscontainermetrics]
      processors: [filter, resource]
      exporters: [prometheusremotewrite]
EOF
}

resource "aws_ssm_parameter" "otel_config_workflow" {
  name  = "/${local.ssm_parameter_prefix}/OTEL_COLLECTOR_CONFIG_WORKFLOW"
  type  = "String"
  value = <<EOF
extensions:
  health_check:

receivers:
  otlp:
    protocols:
      grpc:
        endpoint: 0.0.0.0:4317
      http:
        endpoint: 0.0.0.0:4318
  awsecscontainermetrics:
    collection_interval: 20s

processors:
  batch/traces:
    timeout: 0s
    send_batch_max_size: 10000
  filter:
    metrics:
      include:
        match_type: regexp
        metric_names:
          - .*memory.reserved
          - .*memory.utilized
          - .*cpu.reserved
          - .*cpu.utilized
          - .*cpu.cores
          - ecs.task.network.rate.rx
          - ecs.task.network.rate.tx
          - ecs.task.storage.read_bytes
          - ecs.task.storage.write_bytes
  resource:
    attributes:
      - key: aws.ecs.container.image.id
        action: delete
      - key: aws.ecs.launchtype
        action: delete
      - key: aws.ecs.task.arn
        action: delete
      - key: aws.ecs.task.version
        action: delete
      - key: cloud.availability.zone
        action: delete
      - key: cloud.region
        action: delete

exporters:
  otlphttp:
    traces_endpoint: https://tempo.internal.example.com/v1/traces
    tls:
      insecure: true
  prometheusremotewrite:
    endpoint: https://prometheus.internal.example.com/api/v1/write
    resource_to_telemetry_conversion:
      enabled: true

service:
  extensions: [health_check]
  pipelines:
    traces:
      receivers: [otlp]
      processors: [batch/traces]
      exporters: [otlphttp]
    metrics/ecs:
      receivers: [awsecscontainermetrics]
      processors: [filter, resource]
      exporters: [prometheusremotewrite]
EOF
}

resource "aws_ecs_task_definition" "api" {
  family                   = local.api_task_def_name
  task_role_arn            = aws_iam_role.ecs_task.arn
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  network_mode             = "awsvpc"
  cpu                      = var.api_cpu
  memory                   = var.api_memory
  requires_compatibilities = ["FARGATE"]
  container_definitions = jsonencode([
    {
      readonly_root_filesystem  = false
      enable_cloudwatch_logging = true

      name         = "api"
      cpu          = 0
      memory       = var.api_memory
      essential    = true
      image        = "${module.ecr.repository_url}"
      portMappings = var.api_port_mappings
      environment  = var.api_environment
      command      = var.api_command
      "logConfiguration" : { logDriver = "awsfirelens" }
    }, local.otel_collector, local.firelens_container
  ])

  tags = {
    Name = local.api_task_def_name
    Role = "api"
  }
}

resource "aws_ecs_task_definition" "consumer" {
  count = var.create_consumer ? 1 : 0

  family                   = local.consumer_task_def_name
  task_role_arn            = aws_iam_role.ecs_task.arn
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  network_mode             = "awsvpc"
  cpu                      = var.consumer_cpu
  memory                   = var.consumer_memory
  requires_compatibilities = ["FARGATE"]
  container_definitions = jsonencode([
    {
      readonly_root_filesystem  = false
      enable_cloudwatch_logging = true

      name         = "consumer"
      cpu          = 0
      memory       = var.consumer_memory
      essential    = true
      image        = "${module.ecr.repository_url}"
      portMappings = var.consumer_port_mappings
      environment  = var.consumer_environment
      command      = var.consumer_command
      "logConfiguration" : { logDriver = "awsfirelens" }
    }, local.firelens_container
  ])

  tags = {
    Name = local.consumer_task_def_name
    Role = "consumer"
  }
}

resource "aws_security_group" "http" {
  name        = local.http_security_group_name
  description = "Security group for ECS VPCE"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = local.http_security_group_name
    Role = "http"
  }
}

resource "aws_vpc_endpoint" "ecs" {
  count             = var.create_vpce ? length(local.vpce_service_name_list) : 0
  vpc_endpoint_type = "Interface"
  vpc_id            = var.vpc_id
  subnet_ids        = var.private_subnet_ids

  service_name       = "com.amazonaws.${data.aws_region.current.name}.${local.vpce_service_name_list[count.index]}"
  security_group_ids = [aws_security_group.http.id]

  private_dns_enabled = true

  tags = {
    Name = "${var.name_prefix_region}-vpce-${local.vpce_service_name_list[count.index]}"
    Role = local.vpce_service_name_list[count.index]
  }
}

resource "aws_iam_role" "eventbridge" {
  name = local.eventbridge_role_name

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
          "Service": "events.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name = local.eventbridge_role_name
    Role = "eventbridge"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "eventbridge" {
  role_name   = aws_iam_role.eventbridge.name
  policy_arns = [aws_iam_policy.eventbridge.arn]
}

data "aws_iam_policy_document" "eventbridge" {
  statement {
    effect = "Allow"
    actions = [
      "ecs:RunTask"
    ]
    resources = [
      "arn:aws:ecs:*:${data.aws_caller_identity.current.account_id}:task-definition/${var.name_prefix_region}*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "ecs:TagResource"
    ]
    condition {
      test     = "StringEquals"
      variable = "ecs:CreateAction"
      values = [
        "RunTask"
      ]
    }
    resources = [
      "*"
    ]
  }
}

resource "aws_iam_policy" "eventbridge" {
  name        = local.eventbridge_policy_name
  name_prefix = null
  path        = "/"
  description = "eventbridge"

  policy = data.aws_iam_policy_document.eventbridge.json
  tags = {
    Name = local.eventbridge_policy_name
    Role = "eventbridge"
  }
}

resource "aws_iam_role" "stepfunctions" {
  name = local.stepfunctions_role_name

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
          "Service": "states.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name = local.stepfunctions_role_name
    Role = "stepfunctions"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "stepfunctions" {
  role_name = aws_iam_role.stepfunctions.name
  policy_arns = [
    aws_iam_policy.stepfunctions.arn,
    aws_iam_policy.ecs_task.arn,
    "arn:aws:iam::aws:policy/service-role/AWSLambdaRole",
    "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
  ]
}

data "aws_iam_policy_document" "stepfunctions" {
  statement {
    effect = "Allow"
    actions = [
      "ecs:RunTask",
      "ecs:StopTask",
      "ecs:DescribeTask"
    ]
    resources = [
      "arn:aws:ecs:*:${data.aws_caller_identity.current.account_id}:task-definition/${var.name_prefix_region}*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "iam:PassRole",
      "iam:GetRole",
      "iam:ListAttachedRolePolicies"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "states:StartExecution",
      "states:DescribeExecution",
      "states:StopExecution"
    ]
    resources = [
      "arn:aws:states:*:${data.aws_caller_identity.current.account_id}:*:${var.name_prefix_region}*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "batch:SubmitJob",
      "batch:DescribeJobs",
      "batch:TerminateJob"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "ec2:DescribeSubnets",
      "eks:CreateNodegroup",
      "eks:CreateCluster"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "events:PutTargets",
      "events:PutRule",
      "events:DescribeRule"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "eks:DescribeCluster",
      "eks:DeleteCluster",
      "eks:DeleteNodegroup",
      "eks:DescribeNodegroup"
    ]
    resources = [
      "arn:aws:eks:*:${data.aws_caller_identity.current.account_id}:cluster/${var.name_prefix_region}*"
    ]
  }
}

resource "aws_iam_policy" "stepfunctions" {
  name        = local.stepfunctions_policy_name
  name_prefix = null
  path        = "/"
  description = "stepfunctions"

  policy = data.aws_iam_policy_document.stepfunctions.json
  tags = {
    Name = local.stepfunctions_policy_name
    Role = "stepfunctions"
  }
}

resource "aws_sfn_state_machine" "this" {
  name     = local.state_machine_name
  role_arn = aws_iam_role.stepfunctions.arn

  definition = <<EOF
{
  "Comment": "${var.service_name} machine",
  "StartAt": "ECS RunTask",
  "States": {
    "ECS RunTask": {
      "Type": "Task",
      "Resource" : "arn:aws:states:::ecs:runTask",
      "End": true,
      "Parameters": {
        "LaunchType": "FARGATE",
        "Cluster": "${module.ecs.cluster_id}",
        "TaskDefinition": "${aws_ecs_task_definition.workflow.arn}",
        "PropagateTags" : "TASK_DEFINITION",
        "NetworkConfiguration": {
          "AwsvpcConfiguration": {
            "Subnets": ${jsonencode(var.private_subnet_ids)},
            "AssignPublicIp": "DISABLED",
            "SecurityGroups": [${jsonencode(module.ecs.services[local.ecs_service_name].security_group_id)}]
          }
        },
        "Overrides": {
          "ContainerOverrides": [
            {
              "Name": "workflow",
              "Command.$": "$.command",
              "Memory.$": "$.memory"
            }
          ],
          "Cpu.$": "$.cpu",
          "Memory.$": "States.JsonToString($.memory)"
        }
      }
    }
  }
}
EOF

  tags = {
    Name = local.state_machine_name
    Role = "stepfunctions"
  }
}

resource "aws_ecs_task_definition" "workflow" {
  family                   = local.workflow_task_def_name
  task_role_arn            = aws_iam_role.ecs_task.arn
  execution_role_arn       = aws_iam_role.ecs_task_execution.arn
  network_mode             = "awsvpc"
  cpu                      = 256
  memory                   = 512
  requires_compatibilities = ["FARGATE"]
  container_definitions = jsonencode([
    {
      readonly_root_filesystem  = false
      enable_cloudwatch_logging = true

      name        = "workflow"
      cpu         = 0
      memory      = 512
      essential   = true
      image       = "${module.ecr.repository_url}"
      environment = var.api_environment
      command     = [""]
      "logConfiguration" : { logDriver = "awsfirelens" }
    }, local.otel_collector_workflow, local.firelens_container
  ])

  tags = {
    Name = local.workflow_task_def_name
    Role = "workflow"
  }
}
