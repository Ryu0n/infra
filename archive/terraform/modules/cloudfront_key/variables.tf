variable "ssm_cf_private_key_names" {
  description = "The name list of cloudfront private key in SSM parameter store"
  type        = list(string)
}

variable "ssm_cf_public_key_id_names" {
  description = "The name list of cloudfront public key id in SSM parameter store"
  type        = list(string)
}

variable "cf_public_key_name" {
  description = "The name of cloudfront public key"
  type        = string
}

variable "cf_key_group_name" {
  description = "The name of cloudfront key group"
  type        = string
}
