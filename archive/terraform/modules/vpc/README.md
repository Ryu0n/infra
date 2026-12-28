<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.5.6 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.23 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.53.0 |
| <a name="provider_aws.peer"></a> [aws.peer](#provider\_aws.peer) | 5.53.0 |

## Resources

| Name | Type |
|------|------|
| [aws_default_route_table.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/default_route_table) | resource |
| [aws_egress_only_internet_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/egress_only_internet_gateway) | resource |
| [aws_eip.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip) | resource |
| [aws_internet_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway) | resource |
| [aws_nat_gateway.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway) | resource |
| [aws_route.nat](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.nat_instance](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.peer_internal_accepter](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.peer_internal_vpc_peering](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.peer_internal_vpc_peering_public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.peer_management_accepter](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.peer_management_vpc_peering](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route.peer_management_vpc_peering_public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route) | resource |
| [aws_route53_vpc_association_authorization.internal_peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_vpc_association_authorization) | resource |
| [aws_route53_vpc_association_authorization.peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_vpc_association_authorization) | resource |
| [aws_route53_zone_association.internal_peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone_association) | resource |
| [aws_route53_zone_association.peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route53_zone_association) | resource |
| [aws_route_table.db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table) | resource |
| [aws_route_table_association.db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.default](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_route_table_association.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association) | resource |
| [aws_subnet.db](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.private](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_subnet.public](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet) | resource |
| [aws_vpc.this](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc) | resource |
| [aws_vpc_endpoint.s3_gateway](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_endpoint) | resource |
| [aws_vpc_endpoint_route_table_association.private_s3_gateway](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_endpoint_route_table_association) | resource |
| [aws_vpc_endpoint_route_table_association.public_s3_gateway](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_endpoint_route_table_association) | resource |
| [aws_vpc_peering_connection.peer_internal](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection) | resource |
| [aws_vpc_peering_connection.peer_management](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection) | resource |
| [aws_vpc_peering_connection_accepter.peer_internal](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection_accepter) | resource |
| [aws_vpc_peering_connection_accepter.peer_management](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection_accepter) | resource |
| [aws_vpc_peering_connection_options.peer_internal_requester](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection_options) | resource |
| [aws_vpc_peering_connection_options.peer_management_requester](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_peering_connection_options) | resource |
| [aws_vpc_security_group_ingress_rule.internal_peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule) | resource |
| [aws_nat_gateway.selected](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/nat_gateway) | data source |
| [aws_route53_zone.internal_peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |
| [aws_route53_zone.peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/route53_zone) | data source |
| [aws_security_group.internal_peer](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/security_group) | data source |
| [aws_vpc.selected](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc) | data source |
| [aws_vpc_endpoint.s3_gateway](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc_endpoint) | data source |
| [aws_vpc_peering_connection.peer_internal](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc_peering_connection) | data source |
| [aws_vpc_peering_connection.peer_management](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/vpc_peering_connection) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_auto_create_subnets"></a> [auto\_create\_subnets](#input\_auto\_create\_subnets) | Boolean to control if subnets should be automatically created | `bool` | `true` | no |
| <a name="input_aws_region"></a> [aws\_region](#input\_aws\_region) | The AWS region to deploy the shard storage layer into | `string` | `"ap-northeast-2"` | no |
| <a name="input_azs"></a> [azs](#input\_azs) | List of availability zones in the region | `list(string)` | <pre>[<br>  "ap-northeast-2a"<br>]</pre> | no |
| <a name="input_cidr_count"></a> [cidr\_count](#input\_cidr\_count) | count | `number` | `0` | no |
| <a name="input_create_db_subnets"></a> [create\_db\_subnets](#input\_create\_db\_subnets) | Boolean to control if database subnets should be created | `bool` | `true` | no |
| <a name="input_create_nat_gateway"></a> [create\_nat\_gateway](#input\_create\_nat\_gateway) | Boolean to control if the NAT gateway should be created | `bool` | `false` | no |
| <a name="input_create_peering_internal"></a> [create\_peering\_internal](#input\_create\_peering\_internal) | Boolean to control if the peering to internal vpc should be created | `bool` | `true` | no |
| <a name="input_create_peering_management"></a> [create\_peering\_management](#input\_create\_peering\_management) | Boolean to control if the peering to management vpc should be created | `bool` | `true` | no |
| <a name="input_create_private_subnets"></a> [create\_private\_subnets](#input\_create\_private\_subnets) | Boolean to control if private subnets should be created | `bool` | `true` | no |
| <a name="input_create_public_subnets"></a> [create\_public\_subnets](#input\_create\_public\_subnets) | Boolean to control if public subnets should be created | `bool` | `true` | no |
| <a name="input_create_vpc"></a> [create\_vpc](#input\_create\_vpc) | Boolean to control if the VPC should be created | `bool` | `true` | no |
| <a name="input_db_subnets_cidr"></a> [db\_subnets\_cidr](#input\_db\_subnets\_cidr) | List of CIDR blocks for the database subnets | `list(string)` | `null` | no |
| <a name="input_eks_cluster_names"></a> [eks\_cluster\_names](#input\_eks\_cluster\_names) | Value of eks cluster name | `list(string)` | `null` | no |
| <a name="input_enable_subnet_karpenter_tagging"></a> [enable\_subnet\_karpenter\_tagging](#input\_enable\_subnet\_karpenter\_tagging) | Boolean to tag subnet for the Karpenter subnet discovery | `bool` | `false` | no |
| <a name="input_env"></a> [env](#input\_env) | prd, stg, dev, all, arc | `string` | `"dev"` | no |
| <a name="input_map_public_ip_on_launch"></a> [map\_public\_ip\_on\_launch](#input\_map\_public\_ip\_on\_launch) | Boolean to control if instances in the public subnets should get public IPs | `bool` | `false` | no |
| <a name="input_nat_instance_eni_id"></a> [nat\_instance\_eni\_id](#input\_nat\_instance\_eni\_id) | The NAT instance eni ID | `string` | `null` | no |
| <a name="input_peer_internal_route_table_ids"></a> [peer\_internal\_route\_table\_ids](#input\_peer\_internal\_route\_table\_ids) | The IDs of the two route tables in the internal VPC that get a route back to this VPC | `list(string)` | n/a | yes |
| <a name="input_peer_internal_vpc_id"></a> [peer\_internal\_vpc\_id](#input\_peer\_internal\_vpc\_id) | The ID of the internal VPC to peer with | `string` | n/a | yes |
| <a name="input_peer_management_route_table_ids"></a> [peer\_management\_route\_table\_ids](#input\_peer\_management\_route\_table\_ids) | The IDs of the two route tables in the management VPC that get a route back to this VPC | `list(string)` | n/a | yes |
| <a name="input_peer_management_vpc_id"></a> [peer\_management\_vpc\_id](#input\_peer\_management\_vpc\_id) | The ID of the management VPC to peer with | `string` | n/a | yes |
| <a name="input_private_subnets_cidr"></a> [private\_subnets\_cidr](#input\_private\_subnets\_cidr) | List of CIDR blocks for the private subnets | `list(string)` | `null` | no |
| <a name="input_public_route_table_id"></a> [public\_route\_table\_id](#input\_public\_route\_table\_id) | Existing Public Route Table. If provided, the module will not create a new public route table. | `string` | `null` | no |
| <a name="input_public_subnets_cidr"></a> [public\_subnets\_cidr](#input\_public\_subnets\_cidr) | List of CIDR blocks for the public subnets | `list(string)` | `null` | no |
| <a name="input_region"></a> [region](#input\_region) | Short Region like apn2 (ap-northeast-2) | `string` | `"apn2"` | no |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | The project or product name | `string` | `"peer-test"` | no |
| <a name="input_service_owner"></a> [service\_owner](#input\_service\_owner) | Service Management team or part | `string` | `"DEV"` | no |
| <a name="input_usage"></a> [usage](#input\_usage) | vpc usage | `string` | `"main"` | no |
| <a name="input_vpc_cidr"></a> [vpc\_cidr](#input\_vpc\_cidr) | The CIDR block for the VPC | `string` | `null` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | Existing VPC ID. If provided, the module will not create a new VPC. | `string` | `null` | no |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_db_subnet_ids"></a> [db\_subnet\_ids](#output\_db\_subnet\_ids) | n/a |
| <a name="output_internal_peering_id"></a> [internal\_peering\_id](#output\_internal\_peering\_id) | n/a |
| <a name="output_management_peering_id"></a> [management\_peering\_id](#output\_management\_peering\_id) | n/a |
| <a name="output_private_route_table_ids"></a> [private\_route\_table\_ids](#output\_private\_route\_table\_ids) | n/a |
| <a name="output_private_subnet_ids"></a> [private\_subnet\_ids](#output\_private\_subnet\_ids) | n/a |
| <a name="output_public_subnet_ids"></a> [public\_subnet\_ids](#output\_public\_subnet\_ids) | n/a |
| <a name="output_vpc_cidr"></a> [vpc\_cidr](#output\_vpc\_cidr) | n/a |
| <a name="output_vpc_id"></a> [vpc\_id](#output\_vpc\_id) | n/a |
| <a name="output_vpc_name"></a> [vpc\_name](#output\_vpc\_name) | n/a |
<!-- END_TF_DOCS -->
