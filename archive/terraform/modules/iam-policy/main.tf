resource "aws_iam_policy" "policy" {
  for_each = var.create_policy ? var.policies : {}

  name        = each.key
  name_prefix = each.value.name_prefix
  path        = each.value.path
  description = each.value.description
  policy      = each.value.policy
  tags = merge({
    "Name" : each.key
  }, each.value.tags)
}
