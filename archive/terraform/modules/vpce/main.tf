resource "aws_vpc_endpoint" "this" {
  vpc_endpoint_type = "Interface"
  vpc_id            = var.vpc_id
  subnet_ids        = var.subnet_ids

  for_each     = var.vpc_interface_endpoints
  service_name = "com.amazonaws.${var.region}.${each.value.service_name}"

  security_group_ids = each.value.security_group_ids

  private_dns_enabled = true

  tags = {
    "Name" = each.key
    "Role" = each.value.service_name
  }
}
