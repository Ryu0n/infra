<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.54.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.80.0 |
| <a name="provider_aws.global"></a> [aws.global](#provider\_aws.global) | 5.80.0 |
| <a name="provider_aws.peer"></a> [aws.peer](#provider\_aws.peer) | 5.80.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_acm"></a> [acm](#module\_acm) | terraform-aws-modules/acm/aws | ~> 5.0 |
| <a name="module_cloudfront"></a> [cloudfront](#module\_cloudfront) | terraform-aws-modules/cloudfront/aws | 3.4.0 |
| <a name="module_cloudfront_key"></a> [cloudfront\_key](#module\_cloudfront\_key) | git::https://github.com/Ryu0n/terrapo.git//modules/cloudfront_key | v1.0.53 |
| <a name="module_guardduty"></a> [guardduty](#module\_guardduty) | git::https://github.com/Ryu0n/terrapo.git//modules/guardduty_s3_malware | v1.0.51 |
| <a name="module_route53_records"></a> [route53\_records](#module\_route53\_records) | terraform-aws-modules/acm/aws | ~> 5.0 |
| <a name="module_s3_object_lambda"></a> [s3\_object\_lambda](#module\_s3\_object\_lambda) | git::https://github.com/Ryu0n/terrapo.git//modules/s3_object_lambda | v1.0.49 |

## Resources

| Name | Type |
|------|------|
| [aws_route53_record.cdn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_s3_bucket.cdn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_cors_configuration.cdn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_cors_configuration) | resource |
| [aws_s3_bucket_logging.cdn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_logging) | resource |
| [aws_s3_bucket_policy.oac](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_versioning.cdn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |
| [aws_wafv2_web_acl.cdn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.oac](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_s3_bucket.cdn](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/s3_bucket) | data source |
| [aws_s3_bucket.log](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/s3_bucket) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_account_name"></a> [aws\_account\_name](#input\_aws\_account\_name) | The AWS Account Name | `string` | n/a | yes |
| <a name="input_cf_key_group_name"></a> [cf\_key\_group\_name](#input\_cf\_key\_group\_name) | The name of cloudfront key group | `string` | `null` | no |
| <a name="input_cf_oac_allowed_s3_paths"></a> [cf\_oac\_allowed\_s3\_paths](#input\_cf\_oac\_allowed\_s3\_paths) | The List for allowed s3 paths with oac. (e.g. /public) | `list(string)` | <pre>[<br>  ""<br>]</pre> | no |
| <a name="input_cf_public_key_name"></a> [cf\_public\_key\_name](#input\_cf\_public\_key\_name) | The name of cloudfront public key | `string` | `null` | no |
| <a name="input_cors_rules"></a> [cors\_rules](#input\_cors\_rules) | CORS rules for the S3 bucket | <pre>list(object({<br>    id              = optional(string)<br>    allowed_methods = list(string)<br>    allowed_origins = list(string)<br>    allowed_headers = optional(list(string))<br>    expose_headers  = optional(list(string))<br>    max_age_seconds = optional(number)<br>  }))</pre> | <pre>[<br>  {<br>    "allowed_headers": [<br>      "*"<br>    ],<br>    "allowed_methods": [<br>      "GET",<br>      "PUT",<br>      "HEAD"<br>    ],<br>    "allowed_origins": [<br>      "*"<br>    ]<br>  }<br>]</pre> | no |
| <a name="input_create_cloudfront_key"></a> [create\_cloudfront\_key](#input\_create\_cloudfront\_key) | Is create key for AWS Cloudfront signed url? | `bool` | `false` | no |
| <a name="input_create_guardduty_protection"></a> [create\_guardduty\_protection](#input\_create\_guardduty\_protection) | Is create AWS Guardduty s3 malware protection plan? | `bool` | `false` | no |
| <a name="input_create_s3_bucket"></a> [create\_s3\_bucket](#input\_create\_s3\_bucket) | Whether to create an S3 bucket or use an existing one | `bool` | `true` | no |
| <a name="input_create_s3_object_lambda"></a> [create\_s3\_object\_lambda](#input\_create\_s3\_object\_lambda) | Is create S3 Object Lambda? | `bool` | `false` | no |
| <a name="input_create_waf_protection"></a> [create\_waf\_protection](#input\_create\_waf\_protection) | Is create AWS WAF protection? | `bool` | `false` | no |
| <a name="input_custom_error_response"></a> [custom\_error\_response](#input\_custom\_error\_response) | Custom error response for the CloudFront distribution | `any` | `{}` | no |
| <a name="input_default_cache_behavior_option"></a> [default\_cache\_behavior\_option](#input\_default\_cache\_behavior\_option) | n/a | <pre>object({<br>    compress                   = optional(bool, true)<br>    viewer_protocol_policy     = optional(string, "redirect-to-https")<br>    allowed_methods            = optional(list(string), ["GET", "HEAD"])<br>    cached_methods             = optional(list(string), ["GET", "HEAD"])<br>    cache_policy_id            = optional(string, "658327ea-f89d-4fab-a63d-7e88639e58f6")<br>    origin_request_policy_id   = optional(string, "88a5eaf4-2fd4-4709-b370-b4c650ea3fcf")<br>    response_headers_policy_id = optional(string, "5cc3b908-e619-4b99-88e5-2cf7f45965bd")<br>  })</pre> | `{}` | no |
| <a name="input_domain_name"></a> [domain\_name](#input\_domain\_name) | The domain name for the ACM certificate | `string` | n/a | yes |
| <a name="input_enabled"></a> [enabled](#input\_enabled) | Whether the CloudFront distribution is enabled | `bool` | `true` | no |
| <a name="input_env"></a> [env](#input\_env) | The environment name (e.g. dev, stg, prd) | `string` | `"dev"` | no |
| <a name="input_expected_bucket_owner"></a> [expected\_bucket\_owner](#input\_expected\_bucket\_owner) | The AWS account ID of the expected bucket owner | `string` | `null` | no |
| <a name="input_is_ipv6_enabled"></a> [is\_ipv6\_enabled](#input\_is\_ipv6\_enabled) | Whether IPv6 is enabled for the CloudFront distribution | `bool` | `true` | no |
| <a name="input_lambda_function_arn"></a> [lambda\_function\_arn](#input\_lambda\_function\_arn) | The Arn of lambda function | `string` | `null` | no |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | The name prefix | `string` | n/a | yes |
| <a name="input_name_prefix_region"></a> [name\_prefix\_region](#input\_name\_prefix\_region) | The regional name prefix | `string` | n/a | yes |
| <a name="input_object_prefixes"></a> [object\_prefixes](#input\_object\_prefixes) | List of object prefixes to scan within the S3 bucket | `list(string)` | `[]` | no |
| <a name="input_ordered_cache_behavior"></a> [ordered\_cache\_behavior](#input\_ordered\_cache\_behavior) | An ordered list of cache behaviors for the CloudFront distribution | `any` | `[]` | no |
| <a name="input_price_class"></a> [price\_class](#input\_price\_class) | The price class for the CloudFront distribution | `string` | `"PriceClass_100"` | no |
| <a name="input_retain_on_delete"></a> [retain\_on\_delete](#input\_retain\_on\_delete) | Whether to retain the CloudFront distribution on delete | `bool` | `false` | no |
| <a name="input_s3_custom_policies"></a> [s3\_custom\_policies](#input\_s3\_custom\_policies) | Additional custom policy statements for the S3 bucket | <pre>list(object({<br>    sid = string<br>    principals = list(object({<br>      type        = string<br>      identifiers = list(string)<br>    }))<br>    actions   = list(string)<br>    resources = list(string)<br>    conditions = list(object({<br>      test     = string<br>      variable = string<br>      values   = list(string)<br>    }))<br>  }))</pre> | `[]` | no |
| <a name="input_s3_log_bucket_name"></a> [s3\_log\_bucket\_name](#input\_s3\_log\_bucket\_name) | The name of the S3 bucket for logs | `string` | n/a | yes |
| <a name="input_s3_object_lambda_allowed_features"></a> [s3\_object\_lambda\_allowed\_features](#input\_s3\_object\_lambda\_allowed\_features) | GetObject-Range, GetObject-PartNumber. | `list(string)` | `null` | no |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | The Service Name | `string` | n/a | yes |
| <a name="input_ssm_cf_private_key_names"></a> [ssm\_cf\_private\_key\_names](#input\_ssm\_cf\_private\_key\_names) | The name list of cloudfront private key in SSM parameter store | `list(string)` | `null` | no |
| <a name="input_ssm_cf_public_key_id_names"></a> [ssm\_cf\_public\_key\_id\_names](#input\_ssm\_cf\_public\_key\_id\_names) | The name list of cloudfront public key id in SSM parameter store | `list(string)` | `null` | no |
| <a name="input_tagging_status"></a> [tagging\_status](#input\_tagging\_status) | ENABLED or DISABLED tagging for scanned S3 objects | `string` | `"ENABLED"` | no |
| <a name="input_versioning"></a> [versioning](#input\_versioning) | Versioning configuration for the S3 bucket | <pre>object({<br>    status     = optional(string, "Enabled")<br>    mfa_delete = optional(string, "Disabled")<br>    mfa        = optional(string)<br>  })</pre> | <pre>{<br>  "mfa": null,<br>  "mfa_delete": "Disabled",<br>  "status": "Enabled"<br>}</pre> | no |
| <a name="input_wait_for_deployment"></a> [wait\_for\_deployment](#input\_wait\_for\_deployment) | Whether to wait for the CloudFront distribution deployment | `bool` | `false` | no |
| <a name="input_zone_id"></a> [zone\_id](#input\_zone\_id) | The Route 53 Hosted Zone ID | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_acm_certificate_arn"></a> [acm\_certificate\_arn](#output\_acm\_certificate\_arn) | The ARN of the ACM certificate |
| <a name="output_acm_certificate_domain_validation_options"></a> [acm\_certificate\_domain\_validation\_options](#output\_acm\_certificate\_domain\_validation\_options) | Domain validation options for the ACM certificate |
| <a name="output_acm_distinct_domain_names"></a> [acm\_distinct\_domain\_names](#output\_acm\_distinct\_domain\_names) | Distinct domain names for the ACM certificate |
| <a name="output_cloudfront_distribution_domain_name"></a> [cloudfront\_distribution\_domain\_name](#output\_cloudfront\_distribution\_domain\_name) | The domain name of the CloudFront distribution |
| <a name="output_cloudfront_distribution_hosted_zone_id"></a> [cloudfront\_distribution\_hosted\_zone\_id](#output\_cloudfront\_distribution\_hosted\_zone\_id) | The ID of the CloudFront distribution |
| <a name="output_cloudfront_distribution_id"></a> [cloudfront\_distribution\_id](#output\_cloudfront\_distribution\_id) | The ID of the CloudFront distribution |
| <a name="output_cloudfront_key_group_id"></a> [cloudfront\_key\_group\_id](#output\_cloudfront\_key\_group\_id) | The ID of the CloudFront key group |
| <a name="output_cloudfront_key_group_name"></a> [cloudfront\_key\_group\_name](#output\_cloudfront\_key\_group\_name) | The name of the CloudFront key group |
| <a name="output_cloudfront_origin_access_control_id"></a> [cloudfront\_origin\_access\_control\_id](#output\_cloudfront\_origin\_access\_control\_id) | The ID of the CloudFront origin access control |
| <a name="output_cloudfront_public_key_id"></a> [cloudfront\_public\_key\_id](#output\_cloudfront\_public\_key\_id) | The ID of the CloudFront public key |
| <a name="output_cloudfront_public_key_name"></a> [cloudfront\_public\_key\_name](#output\_cloudfront\_public\_key\_name) | The name of the CloudFront public key |
| <a name="output_guardduty_iam_policy_arn"></a> [guardduty\_iam\_policy\_arn](#output\_guardduty\_iam\_policy\_arn) | ARN of the IAM policy used by GuardDuty Malware Protection |
| <a name="output_guardduty_iam_role_arn"></a> [guardduty\_iam\_role\_arn](#output\_guardduty\_iam\_role\_arn) | ARN of the IAM role used by GuardDuty Malware Protection |
| <a name="output_guardduty_malware_protection_arn"></a> [guardduty\_malware\_protection\_arn](#output\_guardduty\_malware\_protection\_arn) | ARN of the GuardDuty Malware Protection Plan |
| <a name="output_guardduty_malware_protection_created_at"></a> [guardduty\_malware\_protection\_created\_at](#output\_guardduty\_malware\_protection\_created\_at) | Created Date of the GuardDuty Malware Protection Plan |
| <a name="output_guardduty_malware_protection_id"></a> [guardduty\_malware\_protection\_id](#output\_guardduty\_malware\_protection\_id) | ID of the GuardDuty Malware Protection Plan |
| <a name="output_guardduty_malware_protection_status"></a> [guardduty\_malware\_protection\_status](#output\_guardduty\_malware\_protection\_status) | Status of the GuardDuty Malware Protection Plan |
| <a name="output_s3_bucket_arn"></a> [s3\_bucket\_arn](#output\_s3\_bucket\_arn) | The ARN of the S3 bucket for CDN |
| <a name="output_s3_bucket_domain_name"></a> [s3\_bucket\_domain\_name](#output\_s3\_bucket\_domain\_name) | The domain name of the S3 bucket for CDN |
| <a name="output_s3_bucket_id"></a> [s3\_bucket\_id](#output\_s3\_bucket\_id) | The ID of the S3 bucket for CDN |
| <a name="output_waf_arn"></a> [waf\_arn](#output\_waf\_arn) | The ARN of the WAF |
| <a name="output_waf_name"></a> [waf\_name](#output\_waf\_name) | The name of the WAF |
<!-- END_TF_DOCS -->
