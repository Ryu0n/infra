<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.33.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.82.2 |
| <a name="provider_aws.peer"></a> [aws.peer](#provider\_aws.peer) | 5.82.2 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_acm"></a> [acm](#module\_acm) | terraform-aws-modules/acm/aws | ~> 5.0 |
| <a name="module_ecr"></a> [ecr](#module\_ecr) | terraform-aws-modules/ecr/aws | ~> 2.2 |
| <a name="module_ecs"></a> [ecs](#module\_ecs) | terraform-aws-modules/ecs/aws | ~> 5.12.0 |
| <a name="module_route53_records"></a> [route53\_records](#module\_route53\_records) | terraform-aws-modules/acm/aws | ~> 5.0 |

## Resources

| Name | Type |
|------|------|
| [aws_ecs_task_definition.api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_task_definition) | resource |
| [aws_ecs_task_definition.consumer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_task_definition) | resource |
| [aws_ecs_task_definition.workflow](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_task_definition) | resource |
| [aws_iam_policy.doppler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.eventbridge](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.stepfunctions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.ecs_task_execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.eventbridge](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.stepfunctions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachment.doppler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [aws_iam_role_policy_attachments_exclusive.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.ecs_task_execution](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.eventbridge](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.stepfunctions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_lb_listener_certificate.api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_certificate) | resource |
| [aws_lb_listener_rule.api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener_rule) | resource |
| [aws_lb_target_group.api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group) | resource |
| [aws_route53_record.api](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_security_group.http](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_sfn_state_machine.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sfn_state_machine) | resource |
| [aws_ssm_parameter.otel_config](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |
| [aws_ssm_parameter.otel_config_workflow](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |
| [aws_vpc_endpoint.ecs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_endpoint) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.doppler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.ecs_task](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.eventbridge](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.stepfunctions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_roles.doppler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_roles) | data source |
| [aws_lb.alb](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/lb) | data source |
| [aws_lb_listener.https](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/lb_listener) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_api_command"></a> [api\_command](#input\_api\_command) | The command that is passed to the container | `list(string)` | <pre>[<br>  "gunicorn",<br>  "-c",<br>  "gunicorn.conf.py"<br>]</pre> | no |
| <a name="input_api_cpu"></a> [api\_cpu](#input\_api\_cpu) | The number of CPU units used by the task. | `number` | `512` | no |
| <a name="input_api_environment"></a> [api\_environment](#input\_api\_environment) | The environment variables to pass to the container. | <pre>list(object({<br>    name  = string<br>    value = string<br>  }))</pre> | n/a | yes |
| <a name="input_api_memory"></a> [api\_memory](#input\_api\_memory) | The amount of memory (in MiB) used by the task. | `number` | `1024` | no |
| <a name="input_api_port_mappings"></a> [api\_port\_mappings](#input\_api\_port\_mappings) | The port mappings for the API container. | <pre>list(object({<br>    containerPort = number<br>  }))</pre> | <pre>[<br>  {<br>    "containerPort": 80<br>  }<br>]</pre> | no |
| <a name="input_autoscaling_max_capacity"></a> [autoscaling\_max\_capacity](#input\_autoscaling\_max\_capacity) | Maximum number of tasks to run in your service | `number` | `10` | no |
| <a name="input_autoscaling_min_capacity"></a> [autoscaling\_min\_capacity](#input\_autoscaling\_min\_capacity) | Minimum number of tasks to run in your service | `number` | `1` | no |
| <a name="input_autoscaling_policies"></a> [autoscaling\_policies](#input\_autoscaling\_policies) | Map of autoscaling policies to create for the service | `any` | <pre>{<br>  "cpu": {<br>    "policy_type": "TargetTrackingScaling",<br>    "target_tracking_scaling_policy_configuration": {<br>      "predefined_metric_specification": {<br>        "predefined_metric_type": "ECSServiceAverageCPUUtilization"<br>      }<br>    }<br>  },<br>  "memory": {<br>    "policy_type": "TargetTrackingScaling",<br>    "target_tracking_scaling_policy_configuration": {<br>      "predefined_metric_specification": {<br>        "predefined_metric_type": "ECSServiceAverageMemoryUtilization"<br>      }<br>    }<br>  }<br>}</pre> | no |
| <a name="input_autoscaling_scheduled_actions"></a> [autoscaling\_scheduled\_actions](#input\_autoscaling\_scheduled\_actions) | Map of autoscaling scheduled actions to create for the service | `any` | `{}` | no |
| <a name="input_consumer_autoscaling_max_capacity"></a> [consumer\_autoscaling\_max\_capacity](#input\_consumer\_autoscaling\_max\_capacity) | Maximum number of tasks to run in your consumer service | `number` | `10` | no |
| <a name="input_consumer_autoscaling_min_capacity"></a> [consumer\_autoscaling\_min\_capacity](#input\_consumer\_autoscaling\_min\_capacity) | Minimum number of tasks to run in your consumer service | `number` | `1` | no |
| <a name="input_consumer_autoscaling_policies"></a> [consumer\_autoscaling\_policies](#input\_consumer\_autoscaling\_policies) | Map of autoscaling policies to create for the service | `any` | `{}` | no |
| <a name="input_consumer_autoscaling_scheduled_actions"></a> [consumer\_autoscaling\_scheduled\_actions](#input\_consumer\_autoscaling\_scheduled\_actions) | Map of autoscaling scheduled actions to create for the consumer service | `any` | `{}` | no |
| <a name="input_consumer_command"></a> [consumer\_command](#input\_consumer\_command) | The command that is passed to the container | `list(string)` | <pre>[<br>  "python3",<br>  "run_consumer.py"<br>]</pre> | no |
| <a name="input_consumer_cpu"></a> [consumer\_cpu](#input\_consumer\_cpu) | The number of CPU units used by the task. | `number` | `256` | no |
| <a name="input_consumer_environment"></a> [consumer\_environment](#input\_consumer\_environment) | The environment variables to pass to the container. | <pre>list(object({<br>    name  = string<br>    value = string<br>  }))</pre> | `[]` | no |
| <a name="input_consumer_memory"></a> [consumer\_memory](#input\_consumer\_memory) | The amount of memory (in MiB) used by the task. | `number` | `512` | no |
| <a name="input_consumer_port_mappings"></a> [consumer\_port\_mappings](#input\_consumer\_port\_mappings) | The port mappings for the consumer container. | <pre>list(object({<br>    containerPort = number<br>  }))</pre> | `[]` | no |
| <a name="input_container_insights"></a> [container\_insights](#input\_container\_insights) | container insights | `string` | `"enabled"` | no |
| <a name="input_create_consumer"></a> [create\_consumer](#input\_create\_consumer) | Is create consumer for ecs service? | `bool` | `false` | no |
| <a name="input_create_vpce"></a> [create\_vpce](#input\_create\_vpce) | Is create vpc endpoint for ecs service? | `bool` | `true` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | The domain name for the ACM certificate | `string` | n/a | yes |
| <a name="input_enable_autoscaling"></a> [enable\_autoscaling](#input\_enable\_autoscaling) | Is enable autoscaling? | `bool` | `false` | no |
| <a name="input_enable_consumer_autoscaling"></a> [enable\_consumer\_autoscaling](#input\_enable\_consumer\_autoscaling) | Is enable consumer autoscaling? | `bool` | `false` | no |
| <a name="input_env"></a> [env](#input\_env) | The environment name (e.g. dev, stg, prd) | `string` | `"dev"` | no |
| <a name="input_fargate_spot_weight"></a> [fargate\_spot\_weight](#input\_fargate\_spot\_weight) | fargate spot capacity weight | `number` | `0` | no |
| <a name="input_fargate_weight"></a> [fargate\_weight](#input\_fargate\_weight) | fargate capacity weight | `number` | `100` | no |
| <a name="input_is_internal_api"></a> [is\_internal\_api](#input\_is\_internal\_api) | Is the internal api service? | `bool` | `false` | no |
| <a name="input_lb_service_tag"></a> [lb\_service\_tag](#input\_lb\_service\_tag) | The ELB tag values to select. | `string` | `null` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | The name prefix | `string` | n/a | yes |
| <a name="input_name_prefix_region"></a> [name\_prefix\_region](#input\_name\_prefix\_region) | The regional name prefix | `string` | n/a | yes |
| <a name="input_priority"></a> [priority](#input\_priority) | Priority of LB listener rule | `number` | n/a | yes |
| <a name="input_private_subnet_ids"></a> [private\_subnet\_ids](#input\_private\_subnet\_ids) | The AWS Private subnet ids | `list(string)` | n/a | yes |
| <a name="input_repository_image_tag_mutability"></a> [repository\_image\_tag\_mutability](#input\_repository\_image\_tag\_mutability) | repository image tag mutability option | `string` | `"MUTABLE"` | no |
| <a name="input_repository_lifecycle_rules"></a> [repository\_lifecycle\_rules](#input\_repository\_lifecycle\_rules) | Repository lifecycle rules | `any` | <pre>[<br>  {<br>    "action": {<br>      "type": "expire"<br>    },<br>    "description": "Keep last 5 images",<br>    "rulePriority": 1,<br>    "selection": {<br>      "countNumber": 5,<br>      "countType": "imageCountMoreThan",<br>      "tagStatus": "any"<br>    }<br>  }<br>]</pre> | no |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | The name of the service | `string` | n/a | yes |
| <a name="input_ssm_parameter_prefix"></a> [ssm\_parameter\_prefix](#input\_ssm\_parameter\_prefix) | The prefix for ssm parameter | `string` | `null` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The AWS VPC id | `string` | n/a | yes |
| <a name="input_zone_id"></a> [zone\_id](#input\_zone\_id) | The Route 53 Hosted Zone ID | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_acm_certificate_arn"></a> [acm\_certificate\_arn](#output\_acm\_certificate\_arn) | The ARN of the ACM certificate |
| <a name="output_ecr_repository_arn"></a> [ecr\_repository\_arn](#output\_ecr\_repository\_arn) | The ARN of the ECR repository |
| <a name="output_ecs_cluster_id"></a> [ecs\_cluster\_id](#output\_ecs\_cluster\_id) | The ID of the ECS cluster |
| <a name="output_ecs_cluster_name"></a> [ecs\_cluster\_name](#output\_ecs\_cluster\_name) | The Name of the ECS cluster |
| <a name="output_ecs_service_names"></a> [ecs\_service\_names](#output\_ecs\_service\_names) | The ECS service Names |
| <a name="output_ecs_services"></a> [ecs\_services](#output\_ecs\_services) | The ECS service Names |
| <a name="output_ecs_task_definition_arn"></a> [ecs\_task\_definition\_arn](#output\_ecs\_task\_definition\_arn) | The ARN of the ECS task definition |
| <a name="output_iam_policy_document_doppler"></a> [iam\_policy\_document\_doppler](#output\_iam\_policy\_document\_doppler) | The JSON of the Doppler policy document |
| <a name="output_iam_policy_document_ecs_task"></a> [iam\_policy\_document\_ecs\_task](#output\_iam\_policy\_document\_ecs\_task) | The JSON of the ECS task policy document |
| <a name="output_iam_policy_document_eventbridge"></a> [iam\_policy\_document\_eventbridge](#output\_iam\_policy\_document\_eventbridge) | The JSON of the EventBridge policy document |
| <a name="output_iam_policy_document_stepfunctions"></a> [iam\_policy\_document\_stepfunctions](#output\_iam\_policy\_document\_stepfunctions) | The JSON of the StepFunctions policy document |
| <a name="output_iam_policy_doppler"></a> [iam\_policy\_doppler](#output\_iam\_policy\_doppler) | The ARN of the Doppler IAM policy |
| <a name="output_iam_policy_ecs_task"></a> [iam\_policy\_ecs\_task](#output\_iam\_policy\_ecs\_task) | The ARN of the ECS task IAM policy |
| <a name="output_iam_policy_eventbridge"></a> [iam\_policy\_eventbridge](#output\_iam\_policy\_eventbridge) | The ARN of the EventBridge IAM policy |
| <a name="output_iam_policy_stepfunctions"></a> [iam\_policy\_stepfunctions](#output\_iam\_policy\_stepfunctions) | The ARN of the StepFunctions IAM policy |
| <a name="output_iam_role_ecs_task_arn"></a> [iam\_role\_ecs\_task\_arn](#output\_iam\_role\_ecs\_task\_arn) | The ARN of the ECS task role |
| <a name="output_iam_role_ecs_task_execution_arn"></a> [iam\_role\_ecs\_task\_execution\_arn](#output\_iam\_role\_ecs\_task\_execution\_arn) | The ARN of the ECS task execution role |
| <a name="output_iam_role_eventbridge_arn"></a> [iam\_role\_eventbridge\_arn](#output\_iam\_role\_eventbridge\_arn) | The ARN of the EventBridge role |
| <a name="output_iam_role_policy_attachment_doppler"></a> [iam\_role\_policy\_attachment\_doppler](#output\_iam\_role\_policy\_attachment\_doppler) | The policy attachment for Doppler IAM role |
| <a name="output_iam_role_stepfunctions_arn"></a> [iam\_role\_stepfunctions\_arn](#output\_iam\_role\_stepfunctions\_arn) | The ARN of the StepFunctions role |
| <a name="output_lb_listener_certificate_api_arn"></a> [lb\_listener\_certificate\_api\_arn](#output\_lb\_listener\_certificate\_api\_arn) | The ARN of the API load balancer listener certificate |
| <a name="output_lb_listener_rule_api_id"></a> [lb\_listener\_rule\_api\_id](#output\_lb\_listener\_rule\_api\_id) | The ID of the API load balancer listener rule |
| <a name="output_lb_target_group_api_arn"></a> [lb\_target\_group\_api\_arn](#output\_lb\_target\_group\_api\_arn) | The ARN of the API load balancer target group |
| <a name="output_route53_records_fqdns"></a> [route53\_records\_fqdns](#output\_route53\_records\_fqdns) | The FQDNs for the Route 53 records |
| <a name="output_security_group_http_id"></a> [security\_group\_http\_id](#output\_security\_group\_http\_id) | The ID of the VPC endpoint security group |
| <a name="output_vpc_endpoint_ecs_ids"></a> [vpc\_endpoint\_ecs\_ids](#output\_vpc\_endpoint\_ecs\_ids) | The IDs of the ECS VPC endpoints |
<!-- END_TF_DOCS -->
