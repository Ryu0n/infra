<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.33.0 |
| <a name="requirement_awscc"></a> [awscc](#requirement\_awscc) | >= 0.68.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.53.0 |
| <a name="provider_awscc"></a> [awscc](#provider\_awscc) | 1.1.0 |

## Resources

| Name | Type |
|------|------|
| [aws_sns_topic.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic) | resource |
| [aws_sns_topic_policy.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic_policy) | resource |
| [awscc_chatbot_slack_channel_configuration.this](https://registry.terraform.io/providers/hashicorp/awscc/latest/docs/resources/chatbot_slack_channel_configuration) | resource |
| [awscc_iam_role.this](https://registry.terraform.io/providers/hashicorp/awscc/latest/docs/resources/iam_role) | resource |
| [awscc_iam_role_policy.this](https://registry.terraform.io/providers/hashicorp/awscc/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_policy_document.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_chatbot_iam_policy_name"></a> [chatbot\_iam\_policy\_name](#input\_chatbot\_iam\_policy\_name) | The name of the chatbot iam role | `string` | n/a | yes |
| <a name="input_chatbot_iam_role_name"></a> [chatbot\_iam\_role\_name](#input\_chatbot\_iam\_role\_name) | The name of the chatbot iam role | `string` | n/a | yes |
| <a name="input_configuration_name"></a> [configuration\_name](#input\_configuration\_name) | The name of the configuration | `string` | n/a | yes |
| <a name="input_logging_level"></a> [logging\_level](#input\_logging\_level) | The level of the logging ERROR, INFO or NONE | `string` | `"NONE"` | no |
| <a name="input_slack_channel_id"></a> [slack\_channel\_id](#input\_slack\_channel\_id) | The id of the slack channel | `string` | n/a | yes |
| <a name="input_slack_workspace_id"></a> [slack\_workspace\_id](#input\_slack\_workspace\_id) | The id of the slack workspace | `string` | n/a | yes |
| <a name="input_topic_name"></a> [topic\_name](#input\_topic\_name) | The name of the SNS topic | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_chatbot_arn"></a> [chatbot\_arn](#output\_chatbot\_arn) | The ARN of the Chatbot |
<!-- END_TF_DOCS -->
