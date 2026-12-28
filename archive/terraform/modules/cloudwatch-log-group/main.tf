resource "aws_cloudwatch_log_group" "this" {
  for_each = var.cw_log_groups

  name              = each.key
  retention_in_days = each.value.retention_in_days
  skip_destroy      = each.value.skip_destroy
  tags = {
    "Name" = "${each.key}-logs"
  }
}
