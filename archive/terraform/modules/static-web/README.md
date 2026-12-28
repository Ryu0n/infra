## Requirements

| Name                                                                     | Version  |
| ------------------------------------------------------------------------ | -------- |
| <a name="requirement_terraform"></a> [terraform](#requirement_terraform) | >= 1.7.0 |

## Providers

| Name                                             | Version |
| ------------------------------------------------ | ------- |
| <a name="provider_aws"></a> [aws](#provider_aws) | n/a     |

## Modules

| Name                                         | Source                               | Version |
| -------------------------------------------- | ------------------------------------ | ------- |
| <a name="module_acm"></a> [acm](#module_acm) | terraform-aws-modules/acm/aws        | 6.1.1   |
| <a name="module_cdn"></a> [cdn](#module_cdn) | terraform-aws-modules/cloudfront/aws | 5.0.1   |

## Resources

| Name                                                                                                                                                | Type        |
| --------------------------------------------------------------------------------------------------------------------------------------------------- | ----------- |
| [aws_route53_record.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record)                               | resource    |
| [aws_route53_record.site_ipv6](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record)                          | resource    |
| [aws_route53_record.www](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record)                                | resource    |
| [aws_s3_bucket.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket)                                         | resource    |
| [aws_s3_bucket_acl.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_acl)                                 | resource    |
| [aws_s3_bucket_ownership_controls.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls)   | resource    |
| [aws_s3_bucket_policy.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy)                           | resource    |
| [aws_s3_bucket_public_access_block.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource    |
| [aws_iam_policy_document.s3_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document)             | data source |
| [aws_route53_zone.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone)                                | data source |

## Inputs

| Name                                                                                                                        | Description                                                               | Type     | Default            | Required |
| --------------------------------------------------------------------------------------------------------------------------- | ------------------------------------------------------------------------- | -------- | ------------------ | :------: |
| <a name="input_aws_region"></a> [aws_region](#input_aws_region)                                                             | The AWS region to deploy the shard storage layer into                     | `string` | `"ap-northeast-2"` |    no    |
| <a name="input_create_cloudfront_distribution"></a> [create_cloudfront_distribution](#input_create_cloudfront_distribution) | Whether to create a new CloudFront distribution, ACM, and Route53 records | `bool`   | `false`            |    no    |
| <a name="input_route53_domain_name"></a> [route53_domain_name](#input_route53_domain_name)                                  | Previous issued domain name in route53                                    | `string` | `""`               |    no    |
| <a name="input_s3_bucket_name"></a> [s3_bucket_name](#input_s3_bucket_name)                                                 | The s3 bucket name                                                        | `string` | n/a                |   yes    |
| <a name="input_website_domain_name"></a> [website_domain_name](#input_website_domain_name)                                  | The test domain name for the static website                               | `string` | `""`               |    no    |

## Outputs

| Name                                                                                         | Description                    |
| -------------------------------------------------------------------------------------------- | ------------------------------ |
| <a name="output_aws_s3_bucket_arn"></a> [aws_s3_bucket_arn](#output_aws_s3_bucket_arn)       | Full ARN of the repository     |
| <a name="output_website_domain_name"></a> [website_domain_name](#output_website_domain_name) | The domain name of the website |

<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | n/a |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_acm"></a> [acm](#module\_acm) | terraform-aws-modules/acm/aws | 6.1.1 |
| <a name="module_cdn"></a> [cdn](#module\_cdn) | terraform-aws-modules/cloudfront/aws | 5.0.1 |

## Resources

| Name | Type |
|------|------|
| [aws_route53_record.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.site_ipv6](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_route53_record.www](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_record) | resource |
| [aws_s3_bucket.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_acl.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_acl) | resource |
| [aws_s3_bucket_ownership_controls.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_ownership_controls) | resource |
| [aws_s3_bucket_policy.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_policy) | resource |
| [aws_s3_bucket_public_access_block.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_public_access_block) | resource |
| [aws_wafv2_ip_set.white_ip_set](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_ip_set) | resource |
| [aws_wafv2_web_acl.waf_web_acl](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/wafv2_web_acl) | resource |
| [aws_iam_policy_document.s3_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_route53_zone.site](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | The AWS region to deploy the shard storage layer into | `string` | `"ap-northeast-2"` | no |
| <a name="input_create_cloudfront_distribution"></a> [create\_cloudfront\_distribution](#input\_create\_cloudfront\_distribution) | Whether to create a new CloudFront distribution, ACM, and Route53 records | `bool` | `false` | no |
| <a name="input_create_waf_web_acl"></a> [create\_waf\_web\_acl](#input\_create\_waf\_web\_acl) | Whether to create a new WAF for CloudFront distribution | `bool` | `false` | no |
| <a name="input_enable_waf_white_ip_check"></a> [enable\_waf\_white\_ip\_check](#input\_enable\_waf\_white\_ip\_check) | Whether to enable WAF to allow only trusted IP addresses | `bool` | `false` | no |
| <a name="input_env"></a> [env](#input\_env) | prd, stg, dev, all, arc | `string` | `"dev"` | no |
| <a name="input_region"></a> [region](#input\_region) | Short Region like apn2 (ap-northeast-2) | `string` | `"apn2"` | no |
| <a name="input_route53_domain_name"></a> [route53\_domain\_name](#input\_route53\_domain\_name) | Previous issued domain name in route53 | `string` | `""` | no |
| <a name="input_s3_bucket_name"></a> [s3\_bucket\_name](#input\_s3\_bucket\_name) | The s3 bucket name | `string` | n/a | yes |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | The project or product name | `string` | `"test"` | no |
| <a name="input_service_owner"></a> [service\_owner](#input\_service\_owner) | Service Management team or part | `string` | `"DEV"` | no |
| <a name="input_waf_white_ip_addresses"></a> [waf\_white\_ip\_addresses](#input\_waf\_white\_ip\_addresses) | List of trusted IP addresses to allow in WAF | `list(string)` | `[]` | no |
| <a name="input_website_domain_name"></a> [website\_domain\_name](#input\_website\_domain\_name) | The test domain name for the static website | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_aws_s3_bucket_arn"></a> [aws\_s3\_bucket\_arn](#output\_aws\_s3\_bucket\_arn) | Full ARN of the repository |
| <a name="output_website_domain_name"></a> [website\_domain\_name](#output\_website\_domain\_name) | The domain name of the website |
<!-- END_TF_DOCS -->