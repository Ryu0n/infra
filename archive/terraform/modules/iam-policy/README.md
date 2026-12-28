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
| [aws_iam_policy.policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_policy) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_create_policy"></a> [create\_policy](#input\_create\_policy) | Whether to create the IAM policy | `bool` | `true` | no |
| <a name="input_policies"></a> [policies](#input\_policies) | A map of IAM policies to create | <pre>map(object({<br>    name_prefix = string<br>    path        = string<br>    description = string<br>    policy      = string<br>    tags        = map(string)<br>  }))</pre> | `{}` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_arn"></a> [arn](#output\_arn) | The ARNs assigned by AWS to these policies |
| <a name="output_description"></a> [description](#output\_description) | The descriptions of the policies |
| <a name="output_id"></a> [id](#output\_id) | The IDs of the policies |
| <a name="output_name"></a> [name](#output\_name) | The names of the policies |
| <a name="output_path"></a> [path](#output\_path) | The paths of the policies in IAM |
| <a name="output_policy"></a> [policy](#output\_policy) | The policy documents |
<!-- END_TF_DOCS -->
