variable "peering_id" {
  description = "The ID of the VPC Peering Connection."
  type        = string
  default     = ""
}

variable "accepter_vpc_name" {
  description = "The name of the accepter VPC."
  type        = string
  default     = ""
}

variable "accepter_vpc_cidr" {
  description = "The CIDR block of the accepter VPC."
  type        = string
  default     = ""
}

variable "accepter_route_table_ids" {
  description = "The IDs of the accepter route tables to add routes to for the VPC Peering Connection."
  type        = list(string)
  default     = [""]
}

variable "requester_vpc_name" {
  description = "The name of the requester VPC."
  type        = string
  default     = ""
}

variable "requester_vpc_cidr" {
  description = "The CIDR block of the requester VPC."
  type        = string
  default     = ""
}

variable "requester_route_table_ids" {
  description = "The IDs of the requester route tables to add routes to for the VPC Peering Connection."
  type        = list(string)
  default     = [""]
}

variable "is_accepter" {
  description = "VPC peering accpeter? or not?"
  type        = bool
  default     = true
}

locals {
  route_table_ids        = var.is_accepter ? var.accepter_route_table_ids : var.requester_route_table_ids
  destination_cidr_block = var.is_accepter ? var.requester_vpc_cidr : var.accepter_vpc_cidr
}
