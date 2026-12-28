variable "cluster_name" {
  description = "The name of the Redis cluster"
  type        = string
}

variable "parameter_group_name" {
  description = "The name of the Parameter group"
  type        = string
}

variable "multi_az_enabled" {
  description = "multi az enabled, default false"
  type        = bool
  default     = false
}

variable "automatic_failover_enabled" {
  description = "automatic failover enabled, default false"
  type        = bool
  default     = false
}

variable "instance_type" {
  description = "The instance type of the Redis cache nodes"
  type        = string
}

variable "num_cache_clusters" {
  description = "The num of the Redis cluster"
  type        = number
}

variable "engine_version" {
  description = "The version number of the cache engine to be used"
  type        = string
}

variable "vpc_id" {
  description = "The VPC ID where the security group and subnet group will be created"
  type        = string
}

variable "vpc_cidr_block" {
  description = "The CIDR block of the VPC"
  type        = string
}

variable "subnet_ids" {
  description = "List of subnet IDs for the ElastiCache subnet group"
  type        = list(string)
}

variable "subnet_group_name" {
  description = "The name of the Subnet group"
  type        = string
}

variable "security_group_name" {
  description = "The name of the Security group"
  type        = string
}

variable "snapshot_retention_limit" {
  description = "The limit of the Snapshot retention"
  type        = number
  default     = 0
}

variable "snapshot_window" {
  description = "The time of the Snapshot minimum 1 hour (UTC), ex) '00:00-01:00' "
  type        = string
  default     = "00:00-01:00"
}
