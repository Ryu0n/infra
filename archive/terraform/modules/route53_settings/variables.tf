locals {
  is_public_zone = length(var.route53_zone_vpc_list) > 0 ? false : true
  is_sub_domain  = var.main_domain != null ? true : false
}

variable "domain_name" {
  description = "The name of hosting zone"
  type        = string
}

variable "main_domain" {
  description = "The main domain if this is a sub domain"
  type        = string
  default     = null
}

variable "route53_zone_comment" {
  description = "The comment of hosting zone"
  type        = string
  default     = ""
}

variable "route53_zone_vpc_list" {
  description = "List of VPCs to associate with the private hosted zone"
  type = list(object({
    vpc_id     = string
    vpc_region = string
  }))
  default = []
}

variable "acm_subject_alternative_names" {
  description = "The names for acm alternative"
  type        = list(string)
  default     = []
}
