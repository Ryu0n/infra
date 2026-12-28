terraform {
  source = "../../modules/vpc"
}

include "root" {
  path = find_in_parent_folders()
}

inputs = {
  # Service common
  env           = "dev"
  region        = "apn2"
  service_name  = "peer"
  service_owner = "DEV"

  aws_region = "ap-northeast-2"

  # VPC
  create_vpc = true

  # if not create vpc, fill in ids
  vpc_id      = null
  ipv6_igw_id = null

  vpc_cidr = "192.168.128.0/17"
  azs      = ["ap-northeast-2a", "ap-northeast-2c"]

  create_public_subnets  = true
  create_private_subnets = true
  create_db_subnets      = true
  create_nat_gateway     = false

  # Peering targets (environment-specific, read from env)
  peer_management_vpc_id          = get_env("PEER_MANAGEMENT_VPC_ID")
  peer_internal_vpc_id            = get_env("PEER_INTERNAL_VPC_ID")
  peer_management_route_table_ids = split(",", get_env("PEER_MANAGEMENT_ROUTE_TABLE_IDS"))
  peer_internal_route_table_ids   = split(",", get_env("PEER_INTERNAL_ROUTE_TABLE_IDS"))

  auto_create_subnets = true

  # if not auto create subents, fill in subnet cidrs
  public_subnets_cidr  = null
  private_subnets_cidr = null
  db_subnets_cidr      = null
}
