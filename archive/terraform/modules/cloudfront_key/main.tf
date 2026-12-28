resource "tls_private_key" "this" {
  algorithm = "RSA"
  rsa_bits  = 2048
}

resource "aws_ssm_parameter" "private_key" {
  for_each = toset(var.ssm_cf_private_key_names)
  name     = each.value
  type     = "SecureString"
  value    = tls_private_key.this.private_key_pem
}

resource "aws_ssm_parameter" "public_key_id" {
  for_each = toset(var.ssm_cf_public_key_id_names)
  name     = each.value
  type     = "SecureString"
  value    = aws_cloudfront_public_key.this.id
}

resource "aws_cloudfront_public_key" "this" {
  encoded_key = tls_private_key.this.public_key_pem
  name        = var.cf_public_key_name
}

resource "aws_cloudfront_key_group" "this" {
  items = [aws_cloudfront_public_key.this.id]
  name  = var.cf_key_group_name
}
