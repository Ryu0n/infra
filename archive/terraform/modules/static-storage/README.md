## Requirements

No requirements.

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_cdn"></a> [cdn](#module\_cdn) | terraform-aws-modules/cloudfront/aws | 5.0.1 |

## Resources

| Name | Type |
|------|------|
| [aws_iam_access_key.s3_operator_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_access_key) | resource |
| [aws_iam_user.s3_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user) | resource |
| [aws_iam_user_policy.s3_operator](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_user_policy) | resource |
| [aws_s3_bucket.static_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_acl.static_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_acl) | resource |
| [aws_s3_bucket_ownership_controls.static_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.static_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.static_storage](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_wafv2_web_acl.waf_web_acl](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl) | resource |
| [aws_iam_policy_document.s3_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | The AWS region to deploy the shard storage layer into | `string` | `"ap-northeast-2"` | no |
| <a name="input_create_waf_web_acl"></a> [create\_waf\_web\_acl](#input\_create\_waf\_web\_acl) | Whether to create a new WAF for CloudFront distribution | `bool` | `false` | no |
| <a name="input_env"></a> [env](#input\_env) | prd, stg, dev, all, arc | `string` | `"dev"` | no |
| <a name="input_region"></a> [region](#input\_region) | Short Region like apn2 (ap-northeast-2) | `string` | `"apn2"` | no |
| <a name="input_s3_bucket_name"></a> [s3\_bucket\_name](#input\_s3\_bucket\_name) | The s3 bucket name | `string` | n/a | yes |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | The project or product name | `string` | `"test"` | no |
| <a name="input_service_owner"></a> [service\_owner](#input\_service\_owner) | Service Management team or part | `string` | `"DEV"` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_aws_iam_access_key_id"></a> [aws\_iam\_access\_key\_id](#output\_aws\_iam\_access\_key\_id) | The ID of the access key |
| <a name="output_aws_iam_secret_access_key"></a> [aws\_iam\_secret\_access\_key](#output\_aws\_iam\_secret\_access\_key) | The secret access key |
| <a name="output_aws_iam_user_name"></a> [aws\_iam\_user\_name](#output\_aws\_iam\_user\_name) | The name of the IAM user |
| <a name="output_aws_s3_bucket_arn"></a> [aws\_s3\_bucket\_arn](#output\_aws\_s3\_bucket\_arn) | Full ARN of the repository |
