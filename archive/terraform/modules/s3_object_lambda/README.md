<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.54.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.77.0 |

## Resources

| Name | Type |
|------|------|
| [aws_s3_access_point.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_access_point) | resource |
| [aws_s3control_object_lambda_access_point.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3control_object_lambda_access_point) | resource |
| [aws_s3control_object_lambda_access_point_policy.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3control_object_lambda_access_point_policy) | resource |
| [aws_caller_identity.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/caller_identity) | data source |
| [aws_iam_policy_document.access_point](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_iam_policy_document.object_lambda](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy_document) | data source |
| [aws_region.current](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/region) | data source |
| [aws_s3_bucket.selected](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/s3_bucket) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cloudfront_distribution_arn"></a> [cloudfront\_distribution\_arn](#input\_cloudfront\_distribution\_arn) | The arn of the cloudfront distribution | `string` | n/a | yes |
| <a name="input_lambda_function_arn"></a> [lambda\_function\_arn](#input\_lambda\_function\_arn) | The arn of the lambda function | `string` | n/a | yes |
| <a name="input_s3_access_point_name"></a> [s3\_access\_point\_name](#input\_s3\_access\_point\_name) | The name of the s3 access point. | `string` | n/a | yes |
| <a name="input_s3_bucket_name"></a> [s3\_bucket\_name](#input\_s3\_bucket\_name) | The name of the bucket. | `string` | n/a | yes |
| <a name="input_s3_object_lambda_access_point_name"></a> [s3\_object\_lambda\_access\_point\_name](#input\_s3\_object\_lambda\_access\_point\_name) | The name of the object lambda access point. | `string` | n/a | yes |
| <a name="input_s3_object_lambda_allowed_features"></a> [s3\_object\_lambda\_allowed\_features](#input\_s3\_object\_lambda\_allowed\_features) | GetObject-Range, GetObject-PartNumber. | `list(string)` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_s3_access_point_alias"></a> [s3\_access\_point\_alias](#output\_s3\_access\_point\_alias) | The Alias of the S3 Access Point |
| <a name="output_s3_access_point_arn"></a> [s3\_access\_point\_arn](#output\_s3\_access\_point\_arn) | The ARN of the S3 Access Point |
| <a name="output_s3_access_point_domain_name"></a> [s3\_access\_point\_domain\_name](#output\_s3\_access\_point\_domain\_name) | The DNS domain name of the S3 Access Point |
| <a name="output_s3_access_point_endpoints"></a> [s3\_access\_point\_endpoints](#output\_s3\_access\_point\_endpoints) | The VPC endpoints for the S3 Access Point |
| <a name="output_s3_access_point_id"></a> [s3\_access\_point\_id](#output\_s3\_access\_point\_id) | The For Access Point of an AWS Partition S3 Bucket, the AWS account ID and access point name separated by a colon |
| <a name="output_s3_access_point_network_origin"></a> [s3\_access\_point\_network\_origin](#output\_s3\_access\_point\_network\_origin) | The Indicates whether this access point allows access from the public Internet |
| <a name="output_s3_access_point_policy"></a> [s3\_access\_point\_policy](#output\_s3\_access\_point\_policy) | The IAM policy document for the S3 Access Point |
| <a name="output_s3_object_lambda_access_point_alias"></a> [s3\_object\_lambda\_access\_point\_alias](#output\_s3\_object\_lambda\_access\_point\_alias) | The Alias for the S3 Object Lambda Access Point |
| <a name="output_s3_object_lambda_access_point_arn"></a> [s3\_object\_lambda\_access\_point\_arn](#output\_s3\_object\_lambda\_access\_point\_arn) | The ARN of the S3 Object Lambda Access Point |
| <a name="output_s3_object_lambda_access_point_id"></a> [s3\_object\_lambda\_access\_point\_id](#output\_s3\_object\_lambda\_access\_point\_id) | The ID of the S3 Object Lambda Access Point |
| <a name="output_s3_object_lambda_access_point_policy"></a> [s3\_object\_lambda\_access\_point\_policy](#output\_s3\_object\_lambda\_access\_point\_policy) | The IAM policy document for the S3 Object Lambda Access Point |
<!-- END_TF_DOCS -->
