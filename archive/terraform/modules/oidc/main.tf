module "oidc" {
  source  = "terraform-module/github-oidc-provider/aws"
  version = "2.2.1"
  
  create_oidc_provider = var.create_oidc_provider
  create_oidc_role     = var.create_oidc_role
  
  repositories              = var.repositories
  oidc_role_attach_policies = concat(
    var.oidc_role_attach_policies,
    [aws_iam_policy.this.arn]
  )
}

resource "aws_iam_policy" "this" {
  name        = "github-oidc-provider-inline-policy"
  description = "Inline policy for OIDC role"
  policy      = var.oidc_role_attach_inline_policy
}