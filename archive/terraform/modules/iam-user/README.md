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
| [aws_iam_access_key.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_access_key) | resource |
| [aws_iam_group.admin](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group) | resource |
| [aws_iam_group.ai](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group) | resource |
| [aws_iam_group.developer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group) | resource |
| [aws_iam_group.llmops](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group) | resource |
| [aws_iam_group_policy_attachment.admin](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_group_policy_attachment.ai](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_group_policy_attachment.ai_codeartifact](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_group_policy_attachment.developer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_group_policy_attachment.developer_readonly](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_group_policy_attachment.llmops](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_group_policy_attachment.llmops_bedrock](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_group_policy_attachment) | resource |
| [aws_iam_policy.ai](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.developer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_policy.llmops](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |
| [aws_iam_user.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user) | resource |
| [aws_iam_user_group_membership.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_group_membership) | resource |
| [aws_iam_user_login_profile.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_login_profile) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_ai_policy_name"></a> [ai\_policy\_name](#input\_ai\_policy\_name) | The name of the AI policy | `string` | `"ai-policy"` | no |
| <a name="input_create_admin_group"></a> [create\_admin\_group](#input\_create\_admin\_group) | Flag to create admin group | `bool` | `true` | no |
| <a name="input_create_ai_group"></a> [create\_ai\_group](#input\_create\_ai\_group) | Flag to create AI group | `bool` | `false` | no |
| <a name="input_create_developer_group"></a> [create\_developer\_group](#input\_create\_developer\_group) | Flag to create developer group | `bool` | `true` | no |
| <a name="input_create_llmops_group"></a> [create\_llmops\_group](#input\_create\_llmops\_group) | Flag to create LLM Ops group | `bool` | `false` | no |
| <a name="input_developer_policy_name"></a> [developer\_policy\_name](#input\_developer\_policy\_name) | The name of the developer policy | `string` | `"developer-policy"` | no |
| <a name="input_llmops_policy_name"></a> [llmops\_policy\_name](#input\_llmops\_policy\_name) | The name of the LLM Ops policy | `string` | `"llmops-policy"` | no |
| <a name="input_users_info"></a> [users\_info](#input\_users\_info) | Map of users' information | <pre>map(object({<br>    groups = list(string)<br>  }))</pre> | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_admin_group_arn"></a> [admin\_group\_arn](#output\_admin\_group\_arn) | The ARN of the admin IAM group |
| <a name="output_ai_group_arn"></a> [ai\_group\_arn](#output\_ai\_group\_arn) | The ARN of the AI IAM group |
| <a name="output_ai_policy_arn"></a> [ai\_policy\_arn](#output\_ai\_policy\_arn) | The ARN of the AI IAM policy |
| <a name="output_developer_group_arn"></a> [developer\_group\_arn](#output\_developer\_group\_arn) | The ARN of the developer IAM group |
| <a name="output_developer_policy_arn"></a> [developer\_policy\_arn](#output\_developer\_policy\_arn) | The ARN of the developer IAM policy |
| <a name="output_iam_user_info"></a> [iam\_user\_info](#output\_iam\_user\_info) | Information about the created IAM users |
| <a name="output_llmops_group_arn"></a> [llmops\_group\_arn](#output\_llmops\_group\_arn) | The ARN of the llmops IAM group |
| <a name="output_llmops_policy_arn"></a> [llmops\_policy\_arn](#output\_llmops\_policy\_arn) | The ARN of the llmops IAM policy |
<!-- END_TF_DOCS -->
