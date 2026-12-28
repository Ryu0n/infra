variable "iam_roles" {
  description = "Map of IAM role configurations"
  type = map(object({
    description : string
    custom_assume_role_policy : string
    trusted_role_services : list(string)
    managed_policy_arns : list(string)
  }))
  default = {}
}
