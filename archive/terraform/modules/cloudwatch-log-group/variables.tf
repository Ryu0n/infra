variable "cw_log_groups" {
  description = "A map of CloudWatch log groups to create"
  type = map(object({
    retention_in_days = number
    skip_destroy      = bool
  }))
  default = {}
}
