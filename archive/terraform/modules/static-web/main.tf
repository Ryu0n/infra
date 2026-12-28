# provider "aws" {
#   region = var.aws_region
# }

# # CloudFront용 인증서는 반드시 us-east-1에 있어야 함
# provider "aws" {
#   alias  = "virginia"
#   region = "us-east-1"
# }

####################
# S3 Bucket
####################

resource "aws_s3_bucket" "site" {
  bucket = var.s3_bucket_name
}

resource "aws_s3_bucket_public_access_block" "site" {
  bucket = aws_s3_bucket.site.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "site" {
  bucket = aws_s3_bucket.site.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "site" {
  bucket = aws_s3_bucket.site.id

  acl = "private"
  depends_on = [
    aws_s3_bucket_ownership_controls.site,
  ]
}

data "aws_iam_policy_document" "s3_policy" {
  count = var.create_cloudfront_distribution ? 1 : 0
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.site.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [module.cdn[0].cloudfront_distribution_arn]
    }
  }
}

resource "aws_s3_bucket_policy" "site" {
  count = var.create_cloudfront_distribution ? 1 : 0

  bucket = aws_s3_bucket.site.id
  policy = data.aws_iam_policy_document.s3_policy[0].json
}


####################
# Cloudfront
####################

module "cdn" {
  count = var.create_cloudfront_distribution ? 1 : 0

  source  = "terraform-aws-modules/cloudfront/aws"
  version = "5.0.1"

  aliases = ["www.${var.website_domain_name}", var.website_domain_name]

  enabled         = true
  is_ipv6_enabled = true
  price_class     = "PriceClass_All"

  default_root_object = "index.html"

  web_acl_id = var.create_waf_web_acl ? aws_wafv2_web_acl.waf_web_acl[0].arn : null

  custom_error_response = [
    {
      error_code            = 403
      response_code         = 200
      response_page_path    = "/index.html"
      error_caching_min_ttl = 10
    },
    {
      error_code            = 404
      response_code         = 200
      response_page_path    = "/index.html"
      error_caching_min_ttl = 10
    }
  ]

  create_origin_access_identity = false
  create_origin_access_control  = true

  origin_access_control = {
    "s3_oac" = {
      name             = "oac-${var.s3_bucket_name}"
      description      = "CloudFront Access to S3"
      origin_type      = "s3"
      signing_behavior = "always"
      signing_protocol = "sigv4"
    }
  }

  origin = {
    "s3_origin" = {
      origin_id             = "origin-s3-${var.s3_bucket_name}"
      domain_name           = aws_s3_bucket.site.bucket_regional_domain_name
      origin_access_control = "s3_oac"
    }
  }

  default_cache_behavior = {
    target_origin_id       = "origin-s3-${var.s3_bucket_name}"
    viewer_protocol_policy = "redirect-to-https"
  }

  viewer_certificate = {
    acm_certificate_arn = module.acm[0].acm_certificate_arn
    ssl_support_method  = "sni-only"
  }
}

####################
# WAF
####################

resource "aws_wafv2_ip_set" "white_ip_set" {
  count = var.create_waf_web_acl && var.enable_waf_white_ip_check ? 1 : 0

  region            = "us-east-1"
  name               = "${local.name_prefix}-waf-white-ip-set"
  description        = "IP set for trusted IP addresses"
  scope              = "CLOUDFRONT"
  ip_address_version = "IPV4"
  addresses          = var.waf_white_ip_addresses
}

resource "aws_wafv2_web_acl" "waf_web_acl" {
  count = var.create_waf_web_acl ? 1 : 0

  region      = "us-east-1"
  name        = "${local.name_prefix}-waf-web-acl"
  description = "WAF Web ACL for CloudFront distribution"
  scope       = "CLOUDFRONT"

  default_action {
    block {
      custom_response {
        response_code = 405
      }
    }
  }

  rule {
    name     = "AllowTrustedIPs"
    priority = 1
    action {
      allow {}
    }
    statement {
      ip_set_reference_statement {
        arn = aws_wafv2_ip_set.white_ip_set[0].arn
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AllowTrustedIPs"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "${local.name_prefix}-waf-web-acl"
    sampled_requests_enabled   = true
  }
}

####################
# Route53
####################

data "aws_route53_zone" "site" {
  count        = var.create_cloudfront_distribution ? 1 : 0
  name         = var.route53_domain_name
  private_zone = false
}

resource "aws_route53_record" "www" {
  count = var.create_cloudfront_distribution ? 1 : 0

  zone_id = data.aws_route53_zone.site[0].zone_id
  name    = "www.${var.website_domain_name}"
  type    = "CNAME"
  ttl     = "300"

  records = [var.website_domain_name]
}

resource "aws_route53_record" "site" {
  count = var.create_cloudfront_distribution ? 1 : 0

  zone_id = data.aws_route53_zone.site[0].zone_id
  name    = var.website_domain_name
  type    = "A"

  alias {
    name                   = module.cdn[0].cloudfront_distribution_domain_name
    zone_id                = module.cdn[0].cloudfront_distribution_hosted_zone_id
    evaluate_target_health = false
  }
}

resource "aws_route53_record" "site_ipv6" {
  count = var.create_cloudfront_distribution ? 1 : 0

  zone_id = data.aws_route53_zone.site[0].zone_id
  name    = var.website_domain_name
  type    = "AAAA"

  alias {
    name                   = module.cdn[0].cloudfront_distribution_domain_name
    zone_id                = module.cdn[0].cloudfront_distribution_hosted_zone_id
    evaluate_target_health = false
  }
}

####################
# ACM
####################

module "acm" {
  count = var.create_cloudfront_distribution ? 1 : 0

  source  = "terraform-aws-modules/acm/aws"
  version = "6.1.1"

  providers = {
    aws = aws.virginia
  }

  domain_name               = var.website_domain_name
  subject_alternative_names = ["*.${var.website_domain_name}"]

  zone_id = data.aws_route53_zone.site[0].zone_id

  validation_method = "DNS"

  wait_for_validation = true
}
