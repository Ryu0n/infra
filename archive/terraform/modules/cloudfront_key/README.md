<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.54.0 |
| <a name="requirement_tls"></a> [tls](#requirement\_tls) | 4.0.6 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.72.1 |
| <a name="provider_tls"></a> [tls](#provider\_tls) | 4.0.6 |

## Resources

| Name | Type |
|------|------|
| [aws_cloudfront_key_group.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_key_group) | resource |
| [aws_cloudfront_public_key.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/cloudfront_public_key) | resource |
| [aws_ssm_parameter.private_key](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |
| [aws_ssm_parameter.public_key_id](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/ssm_parameter) | resource |
| [tls_private_key.this](https://registry.terraform.io/providers/hashicorp/tls/4.0.6/docs/resources/private_key) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cf_key_group_name"></a> [cf\_key\_group\_name](#input\_cf\_key\_group\_name) | The name of cloudfront key group | `string` | n/a | yes |
| <a name="input_cf_public_key_name"></a> [cf\_public\_key\_name](#input\_cf\_public\_key\_name) | The name of cloudfront public key | `string` | n/a | yes |
| <a name="input_ssm_cf_private_key_names"></a> [ssm\_cf\_private\_key\_names](#input\_ssm\_cf\_private\_key\_names) | The name list of cloudfront private key in SSM parameter store | `list(string)` | n/a | yes |
| <a name="input_ssm_cf_public_key_id_names"></a> [ssm\_cf\_public\_key\_id\_names](#input\_ssm\_cf\_public\_key\_id\_names) | The name list of cloudfront public key id in SSM parameter store | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_cloudfront_key_group_id"></a> [cloudfront\_key\_group\_id](#output\_cloudfront\_key\_group\_id) | The ID of the CloudFront key group |
| <a name="output_cloudfront_key_group_name"></a> [cloudfront\_key\_group\_name](#output\_cloudfront\_key\_group\_name) | The name of the CloudFront key group |
| <a name="output_cloudfront_public_key_id"></a> [cloudfront\_public\_key\_id](#output\_cloudfront\_public\_key\_id) | The ID of the CloudFront public key |
| <a name="output_cloudfront_public_key_name"></a> [cloudfront\_public\_key\_name](#output\_cloudfront\_public\_key\_name) | The name of the CloudFront public key |
| <a name="output_generated_private_key_pem"></a> [generated\_private\_key\_pem](#output\_generated\_private\_key\_pem) | The generated RSA private key in PEM format |
| <a name="output_generated_public_key_pem"></a> [generated\_public\_key\_pem](#output\_generated\_public\_key\_pem) | The generated RSA public key in PEM format |
| <a name="output_private_key_ssm_arns"></a> [private\_key\_ssm\_arns](#output\_private\_key\_ssm\_arns) | The ARN of the SSM Parameter where the private key is stored |
| <a name="output_private_key_ssm_names"></a> [private\_key\_ssm\_names](#output\_private\_key\_ssm\_names) | The name of the SSM Parameter where the private key is stored |
| <a name="output_public_key_id_ssm_arns"></a> [public\_key\_id\_ssm\_arns](#output\_public\_key\_id\_ssm\_arns) | The ARN of the SSM Parameter where the private key is stored |
| <a name="output_public_key_id_ssm_names"></a> [public\_key\_id\_ssm\_names](#output\_public\_key\_id\_ssm\_names) | The name of the SSM Parameter where the private key is stored |
<!-- END_TF_DOCS -->
