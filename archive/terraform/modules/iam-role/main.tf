resource "aws_iam_role" "this" {
  for_each = var.iam_roles

  name        = each.key
  description = each.value.description
  assume_role_policy = each.value.custom_assume_role_policy != null ? each.value.custom_assume_role_policy : jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = each.value.trusted_role_services
        }
      },
    ]
  })
  managed_policy_arns = each.value.managed_policy_arns

  tags = {
    Name = each.key
  }
}
