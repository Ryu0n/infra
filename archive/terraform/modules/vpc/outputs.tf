output "vpc_id" {
  value = var.create_vpc ? aws_vpc.this[0].id : var.vpc_id
}

output "vpc_cidr" {
  value = var.vpc_cidr
}

output "public_subnet_ids" {
  value = var.create_public_subnets ? aws_subnet.public[*].id : null
}

output "private_subnet_ids" {
  value = var.create_private_subnets ? aws_subnet.private[*].id : null
}

output "db_subnet_ids" {
  value = var.create_db_subnets ? aws_subnet.db[*].id : null
}

output "management_peering_id" {
  value = var.create_peering_management ? (var.create_vpc ? aws_vpc_peering_connection.peer_management[0].id : data.aws_vpc_peering_connection.peer_management[0].id) : ""
}

output "internal_peering_id" {
  value = var.create_peering_internal ? (var.create_vpc ? aws_vpc_peering_connection.peer_internal[0].id : data.aws_vpc_peering_connection.peer_internal[0].id) : ""
}

output "vpc_name" {
  value = var.create_vpc ? aws_vpc.this[0].tags["Name"] : null
}

output "private_route_table_ids" {
  value = var.create_private_subnets ? aws_route_table.private[*].id : null
}
