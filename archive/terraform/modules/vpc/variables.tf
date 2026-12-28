# Service common
variable "env" {
  description = "prd, stg, dev, all, arc"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "Short Region like apn2 (ap-northeast-2)"
  type        = string
  default     = "apn2"
}

variable "service_name" {
  description = "The project or product name"
  type        = string
  default     = "peer-test"
}

variable "service_owner" {
  description = "Service Management team or part"
  type        = string
  default     = "DEV"
}

variable "aws_region" {
  description = "The AWS region to deploy the shard storage layer into"
  type        = string
  default     = "ap-northeast-2"
}

variable "usage" {
  description = "vpc usage"
  type        = string
  default     = "main"
}

locals {
  name_prefix = "${var.env}-${var.region}-${var.service_name}"

  common_tags = {
    "Env"       = var.env
    "Service"   = var.service_name
    "Owner"     = var.service_owner
    "Role"      = var.usage
    "Terraform" = "true"
  }
}

# VPC
variable "create_vpc" {
  description = "Boolean to control if the VPC should be created"
  type        = bool
  default     = true
}

variable "vpc_id" {
  description = "Existing VPC ID. If provided, the module will not create a new VPC."
  type        = string
  default     = null
}

variable "public_route_table_id" {
  description = "Existing Public Route Table. If provided, the module will not create a new public route table."
  type        = string
  default     = null
}

variable "nat_instance_eni_id" {
  description = "The NAT instance eni ID"
  type        = string
  default     = null
}


variable "vpc_cidr" {
  description = "The CIDR block for the VPC"
  type        = string
  default     = null
}

variable "azs" {
  description = "List of availability zones in the region"
  type        = list(string)
  default     = ["ap-northeast-2a"]
}

locals {
  azs = [for az in var.azs : substr(az, length(az) - 1, 1)]
}

variable "create_public_subnets" {
  description = "Boolean to control if public subnets should be created"
  type        = bool
  default     = true
}

variable "create_private_subnets" {
  description = "Boolean to control if private subnets should be created"
  type        = bool
  default     = true
}

variable "create_db_subnets" {
  description = "Boolean to control if database subnets should be created"
  type        = bool
  default     = true
}

variable "create_nat_gateway" {
  description = "Boolean to control if the NAT gateway should be created"
  type        = bool
  default     = false
}

variable "create_peering_management" {
  description = "Boolean to control if the peering to management vpc should be created"
  type        = bool
  default     = true
}

variable "create_peering_internal" {
  description = "Boolean to control if the peering to internal vpc should be created"
  type        = bool
  default     = true
}

variable "peer_management_vpc_id" {
  description = "The ID of the management VPC to peer with"
  type        = string
}

variable "peer_internal_vpc_id" {
  description = "The ID of the internal VPC to peer with"
  type        = string
}

variable "peer_management_route_table_ids" {
  description = "The IDs of the two route tables in the management VPC that get a route back to this VPC"
  type        = list(string)
}

variable "peer_internal_route_table_ids" {
  description = "The IDs of the two route tables in the internal VPC that get a route back to this VPC"
  type        = list(string)
}

variable "auto_create_subnets" {
  description = "Boolean to control if subnets should be automatically created"
  type        = bool
  default     = true
}

variable "cidr_count" {
  description = "count"
  type        = number
  default     = 0
}

variable "public_subnets_cidr" {
  description = "List of CIDR blocks for the public subnets"
  type        = list(string)
  default     = null
}

variable "private_subnets_cidr" {
  description = "List of CIDR blocks for the private subnets"
  type        = list(string)
  default     = null
}

variable "db_subnets_cidr" {
  description = "List of CIDR blocks for the database subnets"
  type        = list(string)
  default     = null
}

variable "map_public_ip_on_launch" {
  description = "Boolean to control if instances in the public subnets should get public IPs"
  type        = bool
  default     = false
}

variable "enable_subnet_karpenter_tagging" {
  description = "Boolean to tag subnet for the Karpenter subnet discovery"
  type        = bool
  default     = false
}

variable "eks_cluster_names" {
  description = "Value of eks cluster name"
  type        = list(string)
  default     = null
}

locals {
  new_bits = var.env == "prd" ? 4 : 6
}
