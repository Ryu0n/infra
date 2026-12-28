<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.80.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.85.0 |

## Resources

| Name | Type |
|------|------|
| [aws_chatbot_slack_channel_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/chatbot_slack_channel_configuration) | resource |
| [aws_cloudtrail.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudtrail) | resource |
| [aws_iam_policy.chatbot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.codebuild](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.codepipeline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.github_actions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.telemetry](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_role.chatbot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.codebuild](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.codepipeline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.doppler](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.github_actions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role.telemetry](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role) | resource |
| [aws_iam_role_policy_attachments_exclusive.chatbot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.codebuild](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.codepipeline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.github_actions](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_iam_role_policy_attachments_exclusive.telemetry](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachments_exclusive) | resource |
| [aws_s3_bucket.codepipeline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket.logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_policy.logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_sns_topic.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic) | resource |
| [aws_sns_topic_policy.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/sns_topic_policy) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.chatbot](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.codebuild](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.codepipeline](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.logs](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.sns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.telemetry](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_enable_logging"></a> [enable\_logging](#input\_enable\_logging) | Enable logging for the trail. | `bool` | `true` | no |
| <a name="input_env"></a> [env](#input\_env) | The environment name (e.g. dev, stg, prd) | `string` | `"dev"` | no |
| <a name="input_is_multi_region_trail"></a> [is\_multi\_region\_trail](#input\_is\_multi\_region\_trail) | Whether the trail is created in all regions or just the region where it is created. | `bool` | `true` | no |
| <a name="input_logging_level"></a> [logging\_level](#input\_logging\_level) | The level of the logging ERROR, INFO or NONE | `string` | `"NONE"` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | The name prefix | `string` | n/a | yes |
| <a name="input_name_prefix_region"></a> [name\_prefix\_region](#input\_name\_prefix\_region) | The regional name prefix | `string` | n/a | yes |
| <a name="input_slack_channel_id"></a> [slack\_channel\_id](#input\_slack\_channel\_id) | The id of the slack channel | `string` | n/a | yes |
| <a name="input_slack_workspace_id"></a> [slack\_workspace\_id](#input\_slack\_workspace\_id) | The id of the slack workspace | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_chatbot_slack_channel_configuration_arn"></a> [chatbot\_slack\_channel\_configuration\_arn](#output\_chatbot\_slack\_channel\_configuration\_arn) | The ARN of the Chatbot Slack channel configuration |
| <a name="output_cloudtrail_arn"></a> [cloudtrail\_arn](#output\_cloudtrail\_arn) | The ARN of the CloudTrail. |
| <a name="output_iam_policy_chatbot_arn"></a> [iam\_policy\_chatbot\_arn](#output\_iam\_policy\_chatbot\_arn) | The ARN of the Chatbot IAM policy |
| <a name="output_iam_policy_codebuild_arn"></a> [iam\_policy\_codebuild\_arn](#output\_iam\_policy\_codebuild\_arn) | The ARN of the CodeBuild IAM policy |
| <a name="output_iam_policy_codepipeline_arn"></a> [iam\_policy\_codepipeline\_arn](#output\_iam\_policy\_codepipeline\_arn) | The ARN of the CodePipeline IAM policy |
| <a name="output_iam_policy_document_chatbot"></a> [iam\_policy\_document\_chatbot](#output\_iam\_policy\_document\_chatbot) | The JSON of the Chatbot policy document |
| <a name="output_iam_policy_document_codebuild"></a> [iam\_policy\_document\_codebuild](#output\_iam\_policy\_document\_codebuild) | The JSON of the CodeBuild policy document |
| <a name="output_iam_policy_document_codepipeline"></a> [iam\_policy\_document\_codepipeline](#output\_iam\_policy\_document\_codepipeline) | The JSON of the CodePipeline policy document |
| <a name="output_iam_policy_document_sns"></a> [iam\_policy\_document\_sns](#output\_iam\_policy\_document\_sns) | The JSON of the SNS policy document |
| <a name="output_iam_policy_document_telemetry"></a> [iam\_policy\_document\_telemetry](#output\_iam\_policy\_document\_telemetry) | The JSON of the Telemetry policy document |
| <a name="output_iam_policy_github_actions_name"></a> [iam\_policy\_github\_actions\_name](#output\_iam\_policy\_github\_actions\_name) | The ARN of the GitHub Actions IAM policy |
| <a name="output_iam_policy_telemetry_arn"></a> [iam\_policy\_telemetry\_arn](#output\_iam\_policy\_telemetry\_arn) | The ARN of the Telemetry IAM policy |
| <a name="output_iam_role_chatbot_arn"></a> [iam\_role\_chatbot\_arn](#output\_iam\_role\_chatbot\_arn) | The ARN of the Chatbot IAM role |
| <a name="output_iam_role_codebuild_arn"></a> [iam\_role\_codebuild\_arn](#output\_iam\_role\_codebuild\_arn) | The ARN of the CodeBuild IAM role |
| <a name="output_iam_role_codepipeline_arn"></a> [iam\_role\_codepipeline\_arn](#output\_iam\_role\_codepipeline\_arn) | The ARN of the CodePipeline IAM role |
| <a name="output_iam_role_doppler_arn"></a> [iam\_role\_doppler\_arn](#output\_iam\_role\_doppler\_arn) | The ARN of the Doppler integration IAM role |
| <a name="output_iam_role_github_actions_name"></a> [iam\_role\_github\_actions\_name](#output\_iam\_role\_github\_actions\_name) | The ARN of the GitHub Actions IAM role |
| <a name="output_iam_role_telemetry_arn"></a> [iam\_role\_telemetry\_arn](#output\_iam\_role\_telemetry\_arn) | The ARN of the Telemetry IAM role |
| <a name="output_s3_bucket_codepipeline_arn"></a> [s3\_bucket\_codepipeline\_arn](#output\_s3\_bucket\_codepipeline\_arn) | The ARN of the CodePipeline S3 bucket |
| <a name="output_s3_bucket_codepipeline_name"></a> [s3\_bucket\_codepipeline\_name](#output\_s3\_bucket\_codepipeline\_name) | The name of the CodePipeline S3 bucket |
| <a name="output_s3_bucket_log_name"></a> [s3\_bucket\_log\_name](#output\_s3\_bucket\_log\_name) | The name of the S3 bucket where CloudTrail logs are stored. |
| <a name="output_sns_topic_arn"></a> [sns\_topic\_arn](#output\_sns\_topic\_arn) | The ARN of the SNS topic |
| <a name="output_sns_topic_name"></a> [sns\_topic\_name](#output\_sns\_topic\_name) | The name of the SNS topic |
<!-- END_TF_DOCS -->
