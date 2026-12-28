<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.6 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | ~>5.23 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.53.0 |

## Resources

| Name | Type |
|------|------|
| [aws_route.accepter_peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_vpc_peering_connection_accepter.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection_accepter) | resource |
| [aws_vpc_peering_connection_options.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection_options) | resource |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_accepter_route_table_ids"></a> [accepter\_route\_table\_ids](#input\_accepter\_route\_table\_ids) | The IDs of the accepter route tables to add routes to for the VPC Peering Connection. | `list(string)` | <pre>[<br>  ""<br>]</pre> | no |
| <a name="input_accepter_vpc_cidr"></a> [accepter\_vpc\_cidr](#input\_accepter\_vpc\_cidr) | The CIDR block of the accepter VPC. | `string` | `""` | no |
| <a name="input_accepter_vpc_name"></a> [accepter\_vpc\_name](#input\_accepter\_vpc\_name) | The name of the accepter VPC. | `string` | `""` | no |
| <a name="input_is_accepter"></a> [is\_accepter](#input\_is\_accepter) | VPC peering accpeter? or not? | `bool` | `true` | no |
| <a name="input_peering_id"></a> [peering\_id](#input\_peering\_id) | The ID of the VPC Peering Connection. | `string` | `""` | no |
| <a name="input_requester_route_table_ids"></a> [requester\_route\_table\_ids](#input\_requester\_route\_table\_ids) | The IDs of the requester route tables to add routes to for the VPC Peering Connection. | `list(string)` | <pre>[<br>  ""<br>]</pre> | no |
| <a name="input_requester_vpc_cidr"></a> [requester\_vpc\_cidr](#input\_requester\_vpc\_cidr) | The CIDR block of the requester VPC. | `string` | `""` | no |
| <a name="input_requester_vpc_name"></a> [requester\_vpc\_name](#input\_requester\_vpc\_name) | The name of the requester VPC. | `string` | `""` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_configured_route_tables"></a> [configured\_route\_tables](#output\_configured\_route\_tables) | The IDs of the route tables that have been configured with routes for the peering connection. |
| <a name="output_vpc_peering_connection_id"></a> [vpc\_peering\_connection\_id](#output\_vpc\_peering\_connection\_id) | The ID of the VPC Peering Connection. |
<!-- END_TF_DOCS -->
