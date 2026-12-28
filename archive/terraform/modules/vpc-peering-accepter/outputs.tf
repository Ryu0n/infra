output "vpc_peering_connection_id" {
  description = "The ID of the VPC Peering Connection."
  value       = var.is_accepter ? aws_vpc_peering_connection_accepter.this[0].id : aws_vpc_peering_connection_options.this[0].id
}

output "configured_route_tables" {
  description = "The IDs of the route tables that have been configured with routes for the peering connection."
  value       = local.route_table_ids
}
