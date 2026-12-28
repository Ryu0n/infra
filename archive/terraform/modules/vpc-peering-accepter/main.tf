resource "aws_vpc_peering_connection_accepter" "this" {
  count                     = var.is_accepter ? 1 : 0
  vpc_peering_connection_id = var.peering_id
  auto_accept               = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    Name = "(${var.accepter_vpc_name})-(${var.requester_vpc_name})"
  }
}

resource "aws_vpc_peering_connection_options" "this" {
  count = var.is_accepter ? 0 : 1

  vpc_peering_connection_id = var.peering_id

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "accepter_peer" {
  count = var.is_accepter ? length(local.route_table_ids) : 0

  route_table_id            = local.route_table_ids[count.index]
  destination_cidr_block    = local.destination_cidr_block
  vpc_peering_connection_id = var.peering_id
}
