variable "vpc_id" {
  description = "The ID of the VPC where the endpoint will be created."
  type        = string
}

variable "subnet_ids" {
  description = "A list of subnet IDs to associate with the endpoint."
  type        = list(string)
}

variable "region" {
  description = "The AWS region where the services are located."
  type        = string
}

variable "vpc_interface_endpoints" {
  description = "A map of VPC interface endpoints to create."
  type = map(object({
    service_name       = string
    security_group_ids = list(string)
  }))
}
