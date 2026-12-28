# VPC
data "aws_vpc" "selected" {
  count = var.create_vpc ? 0 : 1
  id    = var.vpc_id
}

resource "aws_vpc" "this" {
  count      = var.create_vpc ? 1 : 0
  cidr_block = var.vpc_cidr

  enable_dns_support   = true
  enable_dns_hostnames = true

  assign_generated_ipv6_cidr_block     = true
  ipv6_cidr_block_network_border_group = var.aws_region

  tags = merge({
    "Name" : "${local.name_prefix}-vpc-${var.usage}"
    "Role" : var.usage
  }, local.common_tags)
}

resource "aws_internet_gateway" "this" {
  count  = var.create_vpc ? 1 : 0
  vpc_id = aws_vpc.this[0].id

  tags = merge({
    "Name" : "${local.name_prefix}-igw-${var.usage}"
    "Role" : var.usage
  }, local.common_tags)
}

# IPv6용 Internet gateway
resource "aws_egress_only_internet_gateway" "this" {
  count  = var.create_vpc ? 1 : 0
  vpc_id = aws_vpc.this[0].id

  tags = merge({
    "Name" : "${local.name_prefix}-eigw-${var.usage}"
    "Role" : var.usage
  }, local.common_tags)
}

data "aws_nat_gateway" "selected" {
  count = var.create_vpc ? 0 : 1

  vpc_id = var.vpc_id
}

resource "aws_eip" "this" {
  count = var.create_nat_gateway || var.nat_instance_eni_id != null ? 1 : 0

  tags = merge({
    "Name" : "${local.name_prefix}-eip-${var.usage}-nat"
    "Role" : "${var.usage}-nat"
  }, local.common_tags)
}

resource "aws_nat_gateway" "this" {
  count         = var.create_nat_gateway ? 1 : 0
  allocation_id = aws_eip.this[count.index].id
  subnet_id     = aws_subnet.public[count.index].id

  depends_on = [aws_internet_gateway.this[0]]

  tags = merge({
    "Name" : "${local.name_prefix}-nat-${var.usage}"
    "Role" : var.usage
  }, local.common_tags)
}

# Subnets

locals {
  karpenter_tags = var.enable_subnet_karpenter_tagging ? {
    for ecn in var.eks_cluster_names : "karpenter.sh/discovery/${ecn}" => "owned"
  } : {}
}

resource "aws_subnet" "public" {
  count  = var.create_public_subnets ? length(var.azs) : 0
  vpc_id = var.create_vpc ? aws_vpc.this[0].id : data.aws_vpc.selected[0].id

  availability_zone               = var.azs[count.index]
  cidr_block                      = var.auto_create_subnets ? cidrsubnet(var.vpc_cidr, local.new_bits, var.cidr_count + count.index) : var.public_subnets_cidr[count.index]
  ipv6_cidr_block                 = var.create_vpc ? cidrsubnet(aws_vpc.this[0].ipv6_cidr_block, 8, var.cidr_count + count.index) : cidrsubnet(data.aws_vpc.selected[0].ipv6_cidr_block, 8, var.cidr_count + count.index)
  assign_ipv6_address_on_creation = false

  map_public_ip_on_launch = var.map_public_ip_on_launch

  tags = merge(
    {
      "Name" : "${local.name_prefix}-sbn-${var.usage}-public-${local.azs[count.index]}"
      "Role" : "${var.usage}-public-${local.azs[count.index]}"
    },
    local.common_tags,
  local.karpenter_tags)
}

resource "aws_subnet" "private" {
  count  = var.create_private_subnets ? length(var.azs) : 0
  vpc_id = var.create_vpc ? aws_vpc.this[0].id : data.aws_vpc.selected[0].id

  availability_zone               = var.azs[count.index]
  cidr_block                      = var.auto_create_subnets ? cidrsubnet(var.vpc_cidr, local.new_bits, var.cidr_count + 2 + count.index) : var.private_subnets_cidr[count.index]
  ipv6_cidr_block                 = var.create_vpc ? cidrsubnet(aws_vpc.this[0].ipv6_cidr_block, 8, var.cidr_count + 2 + count.index) : cidrsubnet(data.aws_vpc.selected[0].ipv6_cidr_block, 8, var.cidr_count + 2 + count.index)
  assign_ipv6_address_on_creation = false

  tags = merge(
    {
      "Name" : "${local.name_prefix}-sbn-${var.usage}-private-${local.azs[count.index]}"
      "Role" : "${var.usage}-private-${local.azs[count.index]}"
    },
  local.common_tags)
}

resource "aws_subnet" "db" {
  count  = var.create_db_subnets ? length(var.azs) : 0
  vpc_id = var.create_vpc ? aws_vpc.this[0].id : data.aws_vpc.selected[0].id

  availability_zone = var.azs[count.index]
  cidr_block        = var.auto_create_subnets ? cidrsubnet(var.vpc_cidr, local.new_bits, var.cidr_count + 4 + count.index) : var.db_subnets_cidr[count.index]

  tags = merge(
    {
      "Name" : "${local.name_prefix}-sbn-${var.usage}-db-${local.azs[count.index]}"
      "Role" : "${var.usage}-db-${local.azs[count.index]}"
    },
  local.common_tags)
}

# Routes
resource "aws_default_route_table" "this" {
  count                  = var.create_vpc ? 1 : 0
  default_route_table_id = aws_vpc.this[0].default_route_table_id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.this[0].id
  }

  route {
    ipv6_cidr_block        = "::/0"
    egress_only_gateway_id = aws_egress_only_internet_gateway.this[0].id
  }

  lifecycle {
    ignore_changes = [route]
  }

  tags = merge({
    "Name" : "${local.name_prefix}-rtb-${var.usage}-public-default"
    "Role" : "default"
  }, local.common_tags)
}

resource "aws_route_table_association" "default" {
  count = var.create_public_subnets ? 1 : 0

  subnet_id      = aws_subnet.public[0].id
  route_table_id = var.public_route_table_id != null ? var.public_route_table_id : aws_default_route_table.this[0].id
}

# PRIVATE
resource "aws_route_table" "private" {
  count  = var.create_private_subnets ? 1 : 0
  vpc_id = var.create_vpc ? aws_vpc.this[0].id : data.aws_vpc.selected[0].id

  tags = merge({
    "Name" : "${local.name_prefix}-rtb-${var.usage}-private"
    "Role" : "${var.usage}-private"
  }, local.common_tags)
}

resource "aws_route" "nat" {
  count                  = var.create_private_subnets && var.create_nat_gateway ? 1 : 0
  destination_cidr_block = "0.0.0.0/0"

  route_table_id = aws_route_table.private[count.index].id
  nat_gateway_id = var.create_nat_gateway ? aws_nat_gateway.this[0].id : data.aws_nat_gateway.selected[0].id
}

resource "aws_route" "nat_instance" {
  count                  = var.create_private_subnets && var.nat_instance_eni_id != null ? 1 : 0
  destination_cidr_block = "0.0.0.0/0"

  route_table_id       = aws_route_table.private[count.index].id
  network_interface_id = var.nat_instance_eni_id
}

resource "aws_route_table_association" "private" {
  count = var.create_private_subnets ? length(var.azs) : 0

  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private[0].id
}

# DB
resource "aws_route_table" "db" {
  count  = var.create_db_subnets ? 1 : 0
  vpc_id = var.create_vpc ? aws_vpc.this[0].id : data.aws_vpc.selected[0].id

  tags = merge({
    "Name" : "${local.name_prefix}-rtb-${var.usage}-db"
    "Role" : "${var.usage}-db"
  }, local.common_tags)
}

resource "aws_route_table_association" "db" {
  count = var.create_db_subnets ? length(var.azs) : 0

  subnet_id      = aws_subnet.db[count.index].id
  route_table_id = aws_route_table.db[0].id
}

# Endpoint

data "aws_vpc_endpoint" "s3_gateway" {
  count        = var.create_vpc ? 0 : 1
  vpc_id       = var.vpc_id
  service_name = "com.amazonaws.${var.aws_region}.s3"
}

resource "aws_vpc_endpoint" "s3_gateway" {
  count        = var.create_vpc ? 1 : 0
  vpc_id       = var.vpc_id != null ? var.vpc_id : aws_vpc.this[0].id
  service_name = "com.amazonaws.${var.aws_region}.s3"

  tags = merge({
    "Name" : "${local.name_prefix}-vpce-${var.usage}-s3"
    "Role" : "${var.usage}-s3"
  }, local.common_tags)
}

resource "aws_vpc_endpoint_route_table_association" "private_s3_gateway" {
  count = var.create_private_subnets ? 1 : 0

  vpc_endpoint_id = var.create_vpc ? aws_vpc_endpoint.s3_gateway[0].id : data.aws_vpc_endpoint.s3_gateway[0].id
  route_table_id  = aws_route_table.private[0].id
}

resource "aws_vpc_endpoint_route_table_association" "public_s3_gateway" {
  count = var.create_public_subnets ? 1 : 0

  vpc_endpoint_id = var.create_vpc ? aws_vpc_endpoint.s3_gateway[0].id : data.aws_vpc_endpoint.s3_gateway[0].id
  route_table_id  = aws_default_route_table.this[0].id
}

# Peering
provider "aws" {
  alias  = "peer"
  region = "ap-northeast-2"
  assume_role {
    role_arn = "arn:aws:iam::123456789012:role/all-peer-role-devops"
  }
}

locals {
  aws_account_id_peer             = "123456789012"
  vpc_id_peer_management          = var.peer_management_vpc_id
  vpc_id_peer_internal            = var.peer_internal_vpc_id
  vpc_cidr_block_peer_management  = "10.0.0.0/16"
  vpc_cidr_block_peer_internal    = "10.1.0.0/16"
  route_table_ids_peer_management = var.peer_management_route_table_ids
  route_table_ids_peer_internal   = var.peer_internal_route_table_ids
}

# managemenet
data "aws_vpc_peering_connection" "peer_management" {
  count  = var.create_vpc ? 0 : 1
  vpc_id = var.vpc_id
  status = "active"

  filter {
    name   = "tag:Role"
    values = ["peer-management"]
  }
}

resource "aws_vpc_peering_connection" "peer_management" {
  count = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_management ? 1 : 0

  vpc_id        = aws_vpc.this[0].id
  peer_vpc_id   = local.vpc_id_peer_management
  peer_owner_id = local.aws_account_id_peer
  auto_accept   = false

  tags = {
    "Name" : "(${local.name_prefix}-vpc-${var.usage})-(prd-apn2-peer-vpc-management)"
    "Role" : "peer-management"
  }
}

resource "aws_route" "peer_management_vpc_peering" {
  count = var.create_private_subnets ? (var.create_peering_management ? 1 : 0) : 0

  route_table_id            = aws_route_table.private[0].id
  destination_cidr_block    = local.vpc_cidr_block_peer_management
  vpc_peering_connection_id = var.create_vpc ? aws_vpc_peering_connection.peer_management[0].id : data.aws_vpc_peering_connection.peer_management[0].id
}


resource "aws_route" "peer_management_vpc_peering_public" {
  count = var.create_public_subnets ? (var.create_peering_management ? 1 : 0) : 0

  route_table_id            = aws_default_route_table.this[0].id
  destination_cidr_block    = local.vpc_cidr_block_peer_management
  vpc_peering_connection_id = var.create_vpc ? aws_vpc_peering_connection.peer_management[0].id : data.aws_vpc_peering_connection.peer_management[0].id
}


resource "aws_vpc_peering_connection_accepter" "peer_management" {
  provider = aws.peer

  count                     = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_management ? 1 : 0
  vpc_peering_connection_id = aws_vpc_peering_connection.peer_management[0].id
  auto_accept               = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    "Name" : "(prd-apn2-peer-vpc-management)-(${local.name_prefix}-vpc-${var.usage})"
    "Role" : "peer-management"
  }
}

resource "aws_vpc_peering_connection_options" "peer_management_requester" {
  count = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_management ? 1 : 0

  vpc_peering_connection_id = aws_vpc_peering_connection.peer_management[0].id

  depends_on = [
    aws_vpc_peering_connection_accepter.peer_management
  ]

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "peer_management_accepter" {
  provider = aws.peer
  count    = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_management ? 2 : 0

  route_table_id            = local.route_table_ids_peer_management[count.index]
  destination_cidr_block    = var.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer_management[0].id
}

# internal
data "aws_vpc_peering_connection" "peer_internal" {
  count  = var.create_vpc ? 0 : 1
  vpc_id = var.vpc_id
  status = "active"

  filter {
    name   = "tag:Role"
    values = ["peer-internal"]
  }
}

resource "aws_vpc_peering_connection" "peer_internal" {
  count = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_internal ? 1 : 0

  vpc_id        = aws_vpc.this[0].id
  peer_vpc_id   = local.vpc_id_peer_internal
  peer_owner_id = local.aws_account_id_peer
  auto_accept   = false

  tags = {
    "Name" : "(${local.name_prefix}-vpc-${var.usage})-(prd-apn2-peer-vpc-internal)"
    "Role" : "peer-internal"
  }
}

resource "aws_route" "peer_internal_vpc_peering" {
  count = var.create_private_subnets ? (var.create_peering_internal ? 1 : 0) : 0

  route_table_id            = aws_route_table.private[0].id
  destination_cidr_block    = local.vpc_cidr_block_peer_internal
  vpc_peering_connection_id = var.create_vpc ? aws_vpc_peering_connection.peer_internal[0].id : data.aws_vpc_peering_connection.peer_internal[0].id
}


resource "aws_route" "peer_internal_vpc_peering_public" {
  count = var.create_public_subnets ? (var.create_peering_internal ? 1 : 0) : 0

  route_table_id            = aws_default_route_table.this[0].id
  destination_cidr_block    = local.vpc_cidr_block_peer_internal
  vpc_peering_connection_id = var.create_vpc ? aws_vpc_peering_connection.peer_internal[0].id : data.aws_vpc_peering_connection.peer_internal[0].id
}


resource "aws_vpc_peering_connection_accepter" "peer_internal" {
  provider = aws.peer

  count                     = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_internal ? 1 : 0
  vpc_peering_connection_id = aws_vpc_peering_connection.peer_internal[0].id
  auto_accept               = true

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  tags = {
    "Name" : "(prd-apn2-peer-vpc-internal)-(${local.name_prefix}-vpc-${var.usage})"
    "Role" : "peer-internal"
  }
}

resource "aws_vpc_peering_connection_options" "peer_internal_requester" {
  count = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_internal ? 1 : 0

  vpc_peering_connection_id = aws_vpc_peering_connection.peer_internal[0].id

  depends_on = [
    aws_vpc_peering_connection_accepter.peer_internal
  ]

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_route" "peer_internal_accepter" {
  provider = aws.peer
  count    = (var.create_private_subnets || var.create_public_subnets) && var.create_peering_internal ? 2 : 0

  route_table_id            = local.route_table_ids_peer_internal[count.index]
  destination_cidr_block    = var.vpc_cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.peer_internal[0].id
}

# route53
data "aws_route53_zone" "peer" {
  provider     = aws.peer
  name         = "example.internal"
  private_zone = true
}

resource "aws_route53_vpc_association_authorization" "peer" {
  count = var.create_vpc && (var.create_peering_internal || var.create_peering_management) ? 1 : 0

  provider = aws.peer
  zone_id  = data.aws_route53_zone.peer.zone_id
  vpc_id   = aws_vpc.this[0].id
}

resource "aws_route53_zone_association" "peer" {
  count = var.create_vpc && (var.create_peering_internal || var.create_peering_management) ? 1 : 0

  zone_id = data.aws_route53_zone.peer.zone_id
  vpc_id  = aws_vpc.this[0].id
}

data "aws_route53_zone" "internal_peer" {
  provider     = aws.peer
  name         = "internal.example.com"
  private_zone = true
}

resource "aws_route53_vpc_association_authorization" "internal_peer" {
  count = var.create_vpc && (var.create_peering_internal || var.create_peering_management) ? 1 : 0

  provider = aws.peer
  zone_id  = data.aws_route53_zone.internal_peer.zone_id
  vpc_id   = aws_vpc.this[0].id
}

resource "aws_route53_zone_association" "internal_peer" {
  count = var.create_vpc && (var.create_peering_internal || var.create_peering_management) ? 1 : 0

  zone_id = data.aws_route53_zone.internal_peer.zone_id
  vpc_id  = aws_vpc.this[0].id
}

data "aws_security_group" "internal_peer" {
  provider = aws.peer
  vpc_id   = local.vpc_id_peer_internal
  tags = {
    Env     = "prd"
    Service = "peer"
    Role    = "internal"
  }
}

resource "aws_vpc_security_group_ingress_rule" "internal_peer" {
  count = var.create_vpc && (var.create_peering_internal || var.create_peering_management) ? 1 : 0

  provider          = aws.peer
  security_group_id = data.aws_security_group.internal_peer.id

  description = "${local.name_prefix}-vpc-${var.usage}"
  cidr_ipv4   = var.vpc_cidr
  ip_protocol = "tcp"
  from_port   = 443
  to_port     = 443

  tags = {
    Name = "${local.name_prefix}-vpc-${var.usage}"
  }
}
