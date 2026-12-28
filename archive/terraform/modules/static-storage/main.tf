####################
# S3 Bucket
####################

resource "aws_s3_bucket" "static_storage" {
  bucket = var.s3_bucket_name
}

resource "aws_s3_bucket_public_access_block" "static_storage" {
  bucket = aws_s3_bucket.static_storage.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_ownership_controls" "static_storage" {
  bucket = aws_s3_bucket.static_storage.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

resource "aws_s3_bucket_acl" "static_storage" {
  bucket = aws_s3_bucket.static_storage.id

  acl = "private"
  depends_on = [
    aws_s3_bucket_ownership_controls.static_storage,
  ]
}

data "aws_iam_policy_document" "s3_policy" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${aws_s3_bucket.static_storage.arn}/*"]

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"
      values   = [module.cdn.cloudfront_distribution_arn]
    }
  }
}

resource "aws_s3_bucket_policy" "static_storage" {
  bucket = aws_s3_bucket.static_storage.id
  policy = data.aws_iam_policy_document.s3_policy.json
}


####################
# Cloudfront
####################

module "cdn" {
  source  = "terraform-aws-modules/cloudfront/aws"
  version = "5.0.1"

  enabled         = true
  is_ipv6_enabled = true
  price_class     = "PriceClass_All"

  default_root_object = "index.html"

  web_acl_id = var.create_waf_web_acl ? aws_wafv2_web_acl.waf_web_acl[0].arn : null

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
      domain_name           = aws_s3_bucket.static_storage.bucket_regional_domain_name
      origin_access_control = "s3_oac"
    }
  }

  default_cache_behavior = {
    target_origin_id       = "origin-s3-${var.s3_bucket_name}"
    viewer_protocol_policy = "redirect-to-https"
  }
}

####################
# WAF
####################

resource "aws_wafv2_web_acl" "waf_web_acl" {
  count = var.create_waf_web_acl ? 1 : 0

  region      = "us-east-1"
  name        = "${local.name_prefix}-waf-web-acl"
  description = "WAF Web ACL for CloudFront distribution"
  scope       = "CLOUDFRONT"

  default_action {
    allow {}
  }

  rule {
    name     = "rate-limit-rule"
    priority = 1
    action {
      block {}
    }

    statement {
      rate_based_statement {
        limit              = 2000
        aggregate_key_type = "IP"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = var.waf_rule_cloudwatch_enabled
      metric_name                = "${local.name_prefix}-rate-limit-metric"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = var.waf_cloudwatch_metrics_enabled
    metric_name                = "${local.name_prefix}-waf-web-acl"
    sampled_requests_enabled   = true
  }
}


####################
# IAM
####################
resource "aws_iam_user" "s3_user" {
  name = "${local.name_prefix}-s3-user"
}

resource "aws_iam_user_policy" "s3_user" {
  name = "s3-user-policy"
  user = aws_iam_user.s3_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action   = ["s3:ListBucket", "s3:GetObject", "s3:PutObject", "s3:PutObjectAcl", "s3:DeleteObject"]
      Effect   = "Allow"
      Resource = "${aws_s3_bucket.static_storage.arn}/*"
    }]
  })
}

resource "aws_iam_access_key" "s3_user_key" {
  user = aws_iam_user.s3_user.name
}