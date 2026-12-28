<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.54.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.78.0 |

## Resources

| Name | Type |
|------|------|
| [aws_acm_certificate.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate) | resource |
| [aws_acm_certificate_validation.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/acm_certificate_validation) | resource |
| [aws_route53_record.acm](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.ns](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_zone.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone) | resource |
| [aws_route53_zone.main](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_acm_subject_alternative_names"></a> [acm\_subject\_alternative\_names](#input\_acm\_subject\_alternative\_names) | The names for acm alternative | `list(string)` | `[]` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | The name of hosting zone | `string` | n/a | yes |
| <a name="input_main_domain"></a> [main\_domain](#input\_main\_domain) | The main domain if this is a sub domain | `string` | `null` | no |
| <a name="input_route53_zone_comment"></a> [route53\_zone\_comment](#input\_route53\_zone\_comment) | The comment of hosting zone | `string` | `""` | no |
| <a name="input_route53_zone_vpc_list"></a> [route53\_zone\_vpc\_list](#input\_route53\_zone\_vpc\_list) | List of VPCs to associate with the private hosted zone | <pre>list(object({<br>    vpc_id     = string<br>    vpc_region = string<br>  }))</pre> | `[]` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_acm_arn"></a> [acm\_arn](#output\_acm\_arn) | The arn of acm |
| <a name="output_acm_domain_name"></a> [acm\_domain\_name](#output\_acm\_domain\_name) | The domain name of acm |
| <a name="output_acm_id"></a> [acm\_id](#output\_acm\_id) | The id of acm |
| <a name="output_acm_status"></a> [acm\_status](#output\_acm\_status) | The status of acm |
| <a name="output_route53_zone_arn"></a> [route53\_zone\_arn](#output\_route53\_zone\_arn) | The arn of route53 hosted zone |
| <a name="output_route53_zone_id"></a> [route53\_zone\_id](#output\_route53\_zone\_id) | The id of route53 hosted zone |
| <a name="output_route53_zone_name_servers"></a> [route53\_zone\_name\_servers](#output\_route53\_zone\_name\_servers) | The name servers of route53 hosted zone |
| <a name="output_route53_zone_primary_name_server"></a> [route53\_zone\_primary\_name\_server](#output\_route53\_zone\_primary\_name\_server) | The primary name server of route53 hosted zone |
<!-- END_TF_DOCS -->
