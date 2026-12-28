<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.33.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.58.0 |

## Resources

| Name | Type |
|------|------|
| [aws_mq_broker.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/mq_broker) | resource |
| [aws_mq_configuration.rabbit](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/mq_configuration) | resource |
| [aws_security_group.mq](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group) | resource |
| [aws_secretsmanager_random_password.user](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/secretsmanager_random_password) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_deployment_mode"></a> [deployment\_mode](#input\_deployment\_mode) | The deployment mode | `string` | `"SINGLE_INSTANCE"` | no |
| <a name="input_engine_type"></a> [engine\_type](#input\_engine\_type) | The type of the broker engine (e.g., 'RabbitMQ' or 'ActiveMQ') | `string` | `"RabbitMQ"` | no |
| <a name="input_engine_version"></a> [engine\_version](#input\_engine\_version) | The version of the broker engine | `string` | `"3.13"` | no |
| <a name="input_host_instance_type"></a> [host\_instance\_type](#input\_host\_instance\_type) | The type of the host instance for the broker | `string` | `"mq.t3.micro"` | no |
| <a name="input_name_prefix_region"></a> [name\_prefix\_region](#input\_name\_prefix\_region) | The regional name prefix | `string` | n/a | yes |
| <a name="input_username"></a> [username](#input\_username) | The username for the broker | `string` | n/a | yes |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The ID of the VPC where the broker is deployed | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_mq_broker_arn"></a> [mq\_broker\_arn](#output\_mq\_broker\_arn) | The ARN of the MQ broker |
| <a name="output_mq_broker_engine_type"></a> [mq\_broker\_engine\_type](#output\_mq\_broker\_engine\_type) | The engine type of the MQ broker |
| <a name="output_mq_broker_engine_version"></a> [mq\_broker\_engine\_version](#output\_mq\_broker\_engine\_version) | The engine version of the MQ broker |
| <a name="output_mq_broker_host_instance_type"></a> [mq\_broker\_host\_instance\_type](#output\_mq\_broker\_host\_instance\_type) | The instance type of the MQ broker |
| <a name="output_mq_broker_id"></a> [mq\_broker\_id](#output\_mq\_broker\_id) | The ID of the MQ broker |
| <a name="output_mq_broker_instances"></a> [mq\_broker\_instances](#output\_mq\_broker\_instances) | The instances assigned to the MQ broker |
| <a name="output_mq_broker_name"></a> [mq\_broker\_name](#output\_mq\_broker\_name) | The name of the MQ broker |
| <a name="output_mq_broker_security_groups"></a> [mq\_broker\_security\_groups](#output\_mq\_broker\_security\_groups) | The security groups assigned to the MQ broker |
| <a name="output_mq_broker_userinfo"></a> [mq\_broker\_userinfo](#output\_mq\_broker\_userinfo) | The user info for the MQ broker |
| <a name="output_mq_rabbit_configuration_arn"></a> [mq\_rabbit\_configuration\_arn](#output\_mq\_rabbit\_configuration\_arn) | The ARN of the MQ configuration |
| <a name="output_mq_rabbit_configuration_id"></a> [mq\_rabbit\_configuration\_id](#output\_mq\_rabbit\_configuration\_id) | The ID of the MQ configuration |
| <a name="output_mq_rabbit_configuration_revision"></a> [mq\_rabbit\_configuration\_revision](#output\_mq\_rabbit\_configuration\_revision) | The latest revision of the MQ configuration |
| <a name="output_security_group_id"></a> [security\_group\_id](#output\_security\_group\_id) | The ID of the security group assigned to the MQ broker |
<!-- END_TF_DOCS -->
