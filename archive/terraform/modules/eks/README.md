<!-- BEGIN_TF_DOCS -->
## Requirements

| Name | Version |
|------|---------|
| <a name="requirement_terraform"></a> [terraform](#requirement\_terraform) | >= 1.7.0 |
| <a name="requirement_aws"></a> [aws](#requirement\_aws) | >= 5.33.0 |
| <a name="requirement_helm"></a> [helm](#requirement\_helm) | = 2.13.2 |
| <a name="requirement_kubectl"></a> [kubectl](#requirement\_kubectl) | >= 1.7.0 |
| <a name="requirement_kubernetes"></a> [kubernetes](#requirement\_kubernetes) | = 2.30.0 |

## Providers

| Name | Version |
|------|---------|
| <a name="provider_aws"></a> [aws](#provider\_aws) | 5.82.2 |
| <a name="provider_helm"></a> [helm](#provider\_helm) | 2.13.2 |
| <a name="provider_kubectl"></a> [kubectl](#provider\_kubectl) | 1.18.0 |

## Modules

| Name | Source | Version |
|------|--------|---------|
| <a name="module_eks"></a> [eks](#module\_eks) | terraform-aws-modules/eks/aws | 20.12.0 |
| <a name="module_iam_assumable_role_ebs_csi"></a> [iam\_assumable\_role\_ebs\_csi](#module\_iam\_assumable\_role\_ebs\_csi) | terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc | 4.7.0 |
| <a name="module_iam_assumable_role_efs_csi"></a> [iam\_assumable\_role\_efs\_csi](#module\_iam\_assumable\_role\_efs\_csi) | terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc | 4.7.0 |
| <a name="module_iam_assumable_role_external_dns"></a> [iam\_assumable\_role\_external\_dns](#module\_iam\_assumable\_role\_external\_dns) | terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc | 4.7.0 |
| <a name="module_iam_assumable_role_karpenter"></a> [iam\_assumable\_role\_karpenter](#module\_iam\_assumable\_role\_karpenter) | terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc | 4.7.0 |

## Resources

| Name | Type |
|------|------|
| [aws_iam_instance_profile.karpenter](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_instance_profile) | resource |
| [aws_iam_role_policy.ebs_csi_role_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.efs_csi_role_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.external_dns_role_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy.karpenter_contoller](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy) | resource |
| [aws_iam_role_policy_attachment.karpenter_ssm_policy](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/iam_role_policy_attachment) | resource |
| [helm_release.argocd](https://registry.terraform.io/providers/hashicorp/helm/2.13.2/docs/resources/release) | resource |
| [helm_release.karpenter](https://registry.terraform.io/providers/hashicorp/helm/2.13.2/docs/resources/release) | resource |
| [helm_release.karpenter_crd](https://registry.terraform.io/providers/hashicorp/helm/2.13.2/docs/resources/release) | resource |
| [helm_release.nginx_ingress_controller](https://registry.terraform.io/providers/hashicorp/helm/2.13.2/docs/resources/release) | resource |
| [kubectl_manifest.namespace_argocd](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.namespace_karpenter](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.namespace_nginx_ingress_controller](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.node_template](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [kubectl_manifest.provisioner](https://registry.terraform.io/providers/gavinbunney/kubectl/latest/docs/resources/manifest) | resource |
| [aws_iam_policy.ssm_managed_instance](https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/iam_policy) | data source |

## Inputs

| Name | Description | Type | Default | Required |
|------|-------------|------|---------|:--------:|
| <a name="input_cluster_name"></a> [cluster\_name](#input\_cluster\_name) | The name of the EKS cluster | `string` | n/a | yes |
| <a name="input_cluster_version"></a> [cluster\_version](#input\_cluster\_version) | The Kubernetes version for the EKS cluster | `string` | `"1.30"` | no |
| <a name="input_create_cloudwatch_log_group"></a> [create\_cloudwatch\_log\_group](#input\_create\_cloudwatch\_log\_group) | Whether to create a CloudWatch log group for the EKS cluster | `bool` | `false` | no |
| <a name="input_enable_nginx_ingress_controller"></a> [enable\_nginx\_ingress\_controller](#input\_enable\_nginx\_ingress\_controller) | Whether to enable the NGINX Ingress Controller | `bool` | `false` | no |
| <a name="input_env"></a> [env](#input\_env) | prd, stg, dev, all, arc | `string` | `"dev"` | no |
| <a name="input_ingress_controller_load_balancer_ssl_cert_arn"></a> [ingress\_controller\_load\_balancer\_ssl\_cert\_arn](#input\_ingress\_controller\_load\_balancer\_ssl\_cert\_arn) | The ARN of the SSL certificate for the NGINX Ingress Controller | `string` | `"value"` | no |
| <a name="input_ingress_controller_load_balancer_type"></a> [ingress\_controller\_load\_balancer\_type](#input\_ingress\_controller\_load\_balancer\_type) | The type of load balancer for the NGINX Ingress Controller | `string` | `"nlb"` | no |
| <a name="input_karpenter_instance_capacity_types"></a> [karpenter\_instance\_capacity\_types](#input\_karpenter\_instance\_capacity\_types) | The capacity types for the Karpenter provisioner | `list(string)` | <pre>[<br>  "on-demand"<br>]</pre> | no |
| <a name="input_karpenter_instance_types"></a> [karpenter\_instance\_types](#input\_karpenter\_instance\_types) | The instance types for the Karpenter provisioner | `list(string)` | <pre>[<br>  "t3a.large"<br>]</pre> | no |
| <a name="input_karpenter_instance_zones"></a> [karpenter\_instance\_zones](#input\_karpenter\_instance\_zones) | The zones for the Karpenter provisioner | `list(string)` | <pre>[<br>  "ap-northeast-2a",<br>  "ap-northeast-2b",<br>  "ap-northeast-2c",<br>  "ap-northeast-2d"<br>]</pre> | no |
| <a name="input_karpenter_taints"></a> [karpenter\_taints](#input\_karpenter\_taints) | The taints for the node provisioned by Karpenter provisioner | `list(map(string))` | `[]` | no |
| <a name="input_manifest_provider_role_arn"></a> [manifest\_provider\_role\_arn](#input\_manifest\_provider\_role\_arn) | The ARN of the IAM role for the helm or kubectl manifest provider | `string` | n/a | yes |
| <a name="input_node_group_instance_capacity_type"></a> [node\_group\_instance\_capacity\_type](#input\_node\_group\_instance\_capacity\_type) | The capacity type for the EKS managed node group | `string` | `"ON_DEMAND"` | no |
| <a name="input_node_group_instance_desired_size"></a> [node\_group\_instance\_desired\_size](#input\_node\_group\_instance\_desired\_size) | The desired size for the EKS managed node group | `number` | n/a | yes |
| <a name="input_node_group_instance_max_size"></a> [node\_group\_instance\_max\_size](#input\_node\_group\_instance\_max\_size) | The maximum size for the EKS managed node group | `number` | n/a | yes |
| <a name="input_node_group_instance_min_size"></a> [node\_group\_instance\_min\_size](#input\_node\_group\_instance\_min\_size) | The minimum size for the EKS managed node group | `number` | n/a | yes |
| <a name="input_node_group_instance_types"></a> [node\_group\_instance\_types](#input\_node\_group\_instance\_types) | The instance types for the EKS managed node group | `list(string)` | <pre>[<br>  "t3a.large"<br>]</pre> | no |
| <a name="input_node_group_instance_volume_size"></a> [node\_group\_instance\_volume\_size](#input\_node\_group\_instance\_volume\_size) | The volume size for the EKS managed node group | `number` | `50` | no |
| <a name="input_node_group_instance_volume_type"></a> [node\_group\_instance\_volume\_type](#input\_node\_group\_instance\_volume\_type) | The volume type for the EKS managed node group | `string` | `"gp3"` | no |
| <a name="input_region"></a> [region](#input\_region) | Short Region like apn2 (ap-northeast-2) | `string` | `"apn2"` | no |
| <a name="input_service_name"></a> [service\_name](#input\_service\_name) | The project or product name | `string` | `"peer-test"` | no |
| <a name="input_service_owner"></a> [service\_owner](#input\_service\_owner) | Service Management team or part | `string` | `"DEV"` | no |
| <a name="input_subnet_ids"></a> [subnet\_ids](#input\_subnet\_ids) | The subnet IDs for the EKS cluster | `list(string)` | n/a | yes |
| <a name="input_usage"></a> [usage](#input\_usage) | The usage of the EKS cluster | `string` | `"main"` | no |
| <a name="input_vpc_id"></a> [vpc\_id](#input\_vpc\_id) | The VPC ID for the EKS cluster | `string` | n/a | yes |

## Outputs

| Name | Description |
|------|-------------|
| <a name="output_cluster_arn"></a> [cluster\_arn](#output\_cluster\_arn) | The ARN of the EKS cluster |
| <a name="output_cluster_certificate_authority_data"></a> [cluster\_certificate\_authority\_data](#output\_cluster\_certificate\_authority\_data) | The certificate-authority-data for the EKS cluster |
| <a name="output_cluster_endpoint"></a> [cluster\_endpoint](#output\_cluster\_endpoint) | The endpoint for the EKS cluster |
| <a name="output_cluster_iam_role_arn"></a> [cluster\_iam\_role\_arn](#output\_cluster\_iam\_role\_arn) | The ARN of the IAM role that provides permissions for the EKS cluster |
| <a name="output_cluster_name"></a> [cluster\_name](#output\_cluster\_name) | The name of the EKS cluster |
<!-- END_TF_DOCS -->
