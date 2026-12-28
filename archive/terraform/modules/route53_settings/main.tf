resource "aws_route53_zone" "this" {
  name    = var.domain_name
  comment = var.route53_zone_comment

  dynamic "vpc" {
    for_each = var.route53_zone_vpc_list
    content {
      vpc_id     = vpc.value.vpc_id
      vpc_region = vpc.value.vpc_region
    }
  }

  lifecycle {
    ignore_changes = [vpc]
  }

  tags = {
    Name = var.domain_name
    Role = var.route53_zone_vpc_list == null ? "public" : "private"
  }
}

data "aws_route53_zone" "main" {
  count = local.is_sub_domain ? 1 : 0
  name  = var.main_domain
}

resource "aws_route53_record" "ns" {
  count   = local.is_public_zone && local.is_sub_domain ? 1 : 0
  zone_id = data.aws_route53_zone.main[0].zone_id
  name    = var.domain_name
  type    = "NS"
  ttl     = "30"
  records = aws_route53_zone.this.name_servers
}

resource "aws_acm_certificate" "this" {
  depends_on                = [aws_route53_zone.this]
  domain_name               = var.domain_name
  validation_method         = "DNS"
  subject_alternative_names = var.acm_subject_alternative_names

  lifecycle {
    create_before_destroy = true
  }

  tags = {
    Name = var.domain_name
    Role = "acm"
  }
}

resource "aws_acm_certificate_validation" "this" {
  certificate_arn = aws_acm_certificate.this.arn
  validation_record_fqdns = [
    for record in aws_route53_record.acm : record.fqdn
  ]
}

resource "aws_route53_record" "acm" {
  for_each = {
    for dvo in aws_acm_certificate.this.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = local.is_sub_domain ? data.aws_route53_zone.main[0].zone_id : aws_route53_zone.this.zone_id
}
