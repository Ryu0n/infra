variable "name_prefix_region" {
  description = "The regional name prefix"
  type        = string
}

locals {
  broker_name         = "${var.name_prefix_region}-mq-broker"
  mq_config_name      = "${var.name_prefix_region}-mq-configuration"
  security_group_name = "${var.name_prefix_region}-sg-mq"
}

variable "engine_type" {
  description = "The type of the broker engine (e.g., 'RabbitMQ' or 'ActiveMQ')"
  type        = string
  default     = "RabbitMQ"
}

variable "engine_version" {
  description = "The version of the broker engine"
  type        = string
  default     = "3.13"
}

variable "host_instance_type" {
  description = "The type of the host instance for the broker"
  type        = string
  default     = "mq.t3.micro"
}

variable "deployment_mode" {
  description = "The deployment mode"
  type        = string
  default     = "SINGLE_INSTANCE"
}

variable "username" {
  description = "The username for the broker"
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC where the broker is deployed"
  type        = string
}
