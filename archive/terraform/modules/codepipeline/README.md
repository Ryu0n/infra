<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.33.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.63.0 |

## Resources

| Name | Type |
|------|------|
| [aws_codebuild_project.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codebuild_project) | resource |
| [aws_codepipeline.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codepipeline) | resource |
| [aws_codestarnotifications_notification_rule.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/codestarnotifications_notification_rule) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_codestarconnections_connection.github](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/codestarconnections_connection) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_build_timeout"></a> [build\_timeout](#input\_build\_timeout) | Timeout for codebuild | `number` | `5` | no |
| <a name="input_buildspec_path"></a> [buildspec\_path](#input\_buildspec\_path) | Path to the buildspec file | `string` | `"buildspec/buildspec.yml"` | no |
| <a name="input_codebuild_role_arn"></a> [codebuild\_role\_arn](#input\_codebuild\_role\_arn) | The arn of the CodeBuild role | `string` | n/a | yes |
| <a name="input_deploy_timeout"></a> [deploy\_timeout](#input\_deploy\_timeout) | Timeout for codedeploy | `number` | `15` | no |
| <a name="input_ecs_cluster_name"></a> [ecs\_cluster\_name](#input\_ecs\_cluster\_name) | The name of the ECS cluster for deployment | `string` | n/a | yes |
| <a name="input_ecs_service_names"></a> [ecs\_service\_names](#input\_ecs\_service\_names) | The name of the ECS service for deployment | `list(string)` | n/a | yes |
| <a name="input_environment_variables"></a> [environment\_variables](#input\_environment\_variables) | List of environment variables for the CodeBuild project | <pre>list(object({<br>    name : string<br>    value : string<br>  }))</pre> | <pre>[<br>  {<br>    "name": "CODEARTIFACT_DOMAIN",<br>    "value": "example-py"<br>  },<br>  {<br>    "name": "CODEARTIFACT_DOMAIN_OWNER",<br>    "value": "123456789012"<br>  },<br>  {<br>    "name": "CODEARTIFACT_REGION",<br>    "value": "ap-northeast-1"<br>  }<br>]</pre> | no |
| <a name="input_github_branch"></a> [github\_branch](#input\_github\_branch) | The name of the branch in the GitHub repository | `string` | `"main"` | no |
| <a name="input_github_repository"></a> [github\_repository](#input\_github\_repository) | The GitHub repository in the format 'owner/repo' | `string` | n/a | yes |
| <a name="input_name_prefix_region"></a> [name\_prefix\_region](#input\_name\_prefix\_region) | name prefix | `string` | n/a | yes |
| <a name="input_notification_event_type_ids"></a> [notification\_event\_type\_ids](#input\_notification\_event\_type\_ids) | The list of the notification event type ids | `list(string)` | <pre>[<br>  "codepipeline-pipeline-stage-execution-failed",<br>  "codepipeline-pipeline-pipeline-execution-failed",<br>  "codepipeline-pipeline-pipeline-execution-canceled",<br>  "codepipeline-pipeline-pipeline-execution-started",<br>  "codepipeline-pipeline-pipeline-execution-resumed",<br>  "codepipeline-pipeline-pipeline-execution-succeeded",<br>  "codepipeline-pipeline-pipeline-execution-superseded"<br>]</pre> | no |
| <a name="input_notification_target_address"></a> [notification\_target\_address](#input\_notification\_target\_address) | The arn of the notification target | `string` | n/a | yes |
| <a name="input_notification_target_type"></a> [notification\_target\_type](#input\_notification\_target\_type) | The type of the notification target | `string` | `"AWSChatbotSlack"` | no |
| <a name="input_pipeline_bucket_name"></a> [pipeline\_bucket\_name](#input\_pipeline\_bucket\_name) | The name of the CodePipeline artifact store bucket | `string` | n/a | yes |
| <a name="input_pipeline_role_arn"></a> [pipeline\_role\_arn](#input\_pipeline\_role\_arn) | The arn of the CodePipeline role | `string` | n/a | yes |
| <a name="input_source_output_artifact_format"></a> [source\_output\_artifact\_format](#input\_source\_output\_artifact\_format) | The format of source output artifact | `string` | `"CODE_ZIP"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_codepipeline_arn"></a> [codepipeline\_arn](#output\_codepipeline\_arn) | The ARN of the CodePipeline |
<!-- END_TF_DOCS -->
