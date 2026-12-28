<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 4.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.53.0 |

## Resources

| Name | Type |
|------|------|
| [aws_ecs_task_definition.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ecs_task_definition) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_task_defs"></a> [task\_defs](#input\_task\_defs) | Map of ECS task definitions | <pre>map(object({<br>    task_role_arn            = string<br>    execution_role_arn       = string<br>    network_mode             = string<br>    cpu                      = string<br>    memory                   = string<br>    requires_compatibilities = list(string)<br>    container_definitions    = any<br>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_ecs_task_definition_arns"></a> [ecs\_task\_definition\_arns](#output\_ecs\_task\_definition\_arns) | The ARNs of the created ECS task definitions |
<!-- END_TF_DOCS -->
