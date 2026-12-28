variable "create_oidc_provider" {
  description = "Whether to create the OIDC provider"
  type        = bool
  default     = true
}

variable "create_oidc_role" {
  description = "Whether to create the OIDC role"
  type        = bool
  default     = true
}

variable "repositories" {
  description = "List of GitHub repositories to configure with OIDC"
  type        = list(string)
  default     = []
}

variable "oidc_role_attach_policies" {
  description = "List of IAM policy ARNs to attach to the OIDC role"
  type        = list(string)
  default     = []
}

variable "oidc_role_attach_inline_policy" {
  description = "Inline policy to attach to the OIDC role"
  type        = string
}