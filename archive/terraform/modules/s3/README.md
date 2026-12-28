<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.27 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.66.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_guardduty"></a> [guardduty](#module\_guardduty) | git::https://github.com/Ryu0n/terrapo.git//modules/guardduty_s3_malware | v1.0.38 |

## Resources

| Name | Type |
|------|------|
| [aws_s3_bucket.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket) | resource |
| [aws_s3_bucket_cors_configuration.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_cors_configuration) | resource |
| [aws_s3_bucket_versioning.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket_versioning) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_buckets"></a> [buckets](#input\_buckets) | A list of S3 bucket configurations | <pre>map(object({<br>    expected_bucket_owner = optional(string)<br>    cors_rules = optional(list(object({<br>      id              = optional(string)<br>      allowed_methods = list(string)<br>      allowed_origins = list(string)<br>      allowed_headers = list(string)<br>      expose_headers  = list(string)<br>      max_age_seconds = optional(number)<br>    })))<br>    versioning = object({<br>      status     = string<br>      mfa        = optional(string)<br>      mfa_delete = optional(string)<br>    })<br>    guardduty_protection = object({<br>      object_prefixes = list(string)<br>      tagging_status  = string<br>    })<br>  }))</pre> | n/a | yes |
| <a name="input_name_prefix"></a> [name\_prefix](#input\_name\_prefix) | The name prefix | `string` | n/a | yes |
| <a name="input_name_prefix_region"></a> [name\_prefix\_region](#input\_name\_prefix\_region) | The regional name prefix | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_bucket_arns"></a> [bucket\_arns](#output\_bucket\_arns) | The ARNs of the S3 buckets |
| <a name="output_bucket_ids"></a> [bucket\_ids](#output\_bucket\_ids) | The IDs of the S3 buckets |
| <a name="output_bucket_regional_domain_names"></a> [bucket\_regional\_domain\_names](#output\_bucket\_regional\_domain\_names) | The ARNs of the S3 buckets |
| <a name="output_bucket_versioning"></a> [bucket\_versioning](#output\_bucket\_versioning) | Versioning for each S3 bucket |
<!-- END_TF_DOCS -->
