data "aws_caller_identity" "current" {}

provider "aws" {
  alias  = "global"
  region = "us-east-1"
  assume_role {
    role_arn = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:role/${var.env}-${var.aws_account_name}-role-devops"
  }
}

provider "aws" {
  alias  = "peer"
  region = "ap-northeast-2"
  assume_role {
    role_arn = "arn:aws:iam::123456789012:role/all-peer-role-devops"
  }
}

module "acm" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 5.0"

  providers = {
    aws = aws.global
  }

  domain_name = var.domain_name

  subject_alternative_names = [
    "*.cdn.${var.domain_name}",
    "*.api.${var.domain_name}",
    "*.${var.domain_name}"
  ]
  validation_method = "DNS"

  create_route53_records  = false
  validation_record_fqdns = module.route53_records.validation_route53_record_fqdns
}

module "route53_records" {
  source  = "terraform-aws-modules/acm/aws"
  version = "~> 5.0"

  providers = {
    aws = aws.peer
  }

  create_certificate          = false
  create_route53_records_only = true

  validation_method = "DNS"

  distinct_domain_names = module.acm.distinct_domain_names
  zone_id               = var.zone_id

  acm_certificate_domain_validation_options = module.acm.acm_certificate_domain_validation_options
}

resource "aws_route53_record" "cdn" {
  provider = aws.peer

  zone_id = var.zone_id
  name    = local.cdn_host_name
  type    = "A"

  alias {
    name                   = module.cloudfront.cloudfront_distribution_domain_name
    zone_id                = module.cloudfront.cloudfront_distribution_hosted_zone_id
    evaluate_target_health = false
  }
}

data "aws_s3_bucket" "cdn" {
  count  = var.create_s3_bucket ? 0 : 1
  bucket = local.s3_bucket_name
}

resource "aws_s3_bucket" "cdn" {
  count  = var.create_s3_bucket ? 1 : 0
  bucket = local.s3_bucket_name
  tags = {
    Name = local.s3_bucket_name
    Role = "data"
  }
}

resource "aws_s3_bucket_cors_configuration" "cdn" {
  count                 = var.create_s3_bucket ? 1 : 0
  bucket                = aws_s3_bucket.cdn[0].id
  expected_bucket_owner = var.expected_bucket_owner


  dynamic "cors_rule" {
    for_each = var.cors_rules

    content {
      id              = try(cors_rule.value["id"], null)
      allowed_methods = cors_rule.value["allowed_methods"]
      allowed_origins = cors_rule.value["allowed_origins"]
      allowed_headers = try(cors_rule.value["allowed_headers"], null)
      expose_headers  = try(cors_rule.value["expose_headers"], null)
      max_age_seconds = try(cors_rule.value["max_age_seconds"], null)
    }
  }
}

resource "aws_s3_bucket_versioning" "cdn" {
  count = var.create_s3_bucket ? 1 : 0

  bucket                = aws_s3_bucket.cdn[0].id
  expected_bucket_owner = var.expected_bucket_owner
  mfa                   = try(var.versioning["mfa"], null)

  versioning_configuration {
    status     = try(var.versioning["status"], "Enabled")
    mfa_delete = try(var.versioning["mfa_delete"], "Disabled")
  }
}

data "aws_s3_bucket" "log" {
  count  = var.create_s3_bucket ? 1 : 0
  bucket = var.s3_log_bucket_name
}

resource "aws_s3_bucket_logging" "cdn" {
  count = var.create_s3_bucket ? 1 : 0

  bucket = aws_s3_bucket.cdn[0].id

  target_bucket = data.aws_s3_bucket.log[0].id
  target_prefix = "${var.name_prefix_region}/s3"
}

module "s3_object_lambda" {
  count = var.create_s3_bucket && var.create_s3_object_lambda ? 1 : 0

  source = "git::https://github.com/Ryu0n/terrapo.git//modules/s3_object_lambda?ref=v1.0.49"

  s3_bucket_name                     = aws_s3_bucket.cdn[0].id
  s3_access_point_name               = local.s3_access_point_name
  s3_object_lambda_access_point_name = local.s3_object_lambda_access_point_name
  s3_object_lambda_allowed_features  = var.s3_object_lambda_allowed_features
  lambda_function_arn                = var.lambda_function_arn
  cloudfront_distribution_arn        = module.cloudfront.cloudfront_distribution_arn
}

resource "aws_s3_bucket_policy" "oac" {
  bucket = var.create_s3_bucket ? aws_s3_bucket.cdn[0].id : data.aws_s3_bucket.cdn[0].id
  policy = data.aws_iam_policy_document.oac.json
}

data "aws_iam_policy_document" "oac" {
  statement {
    sid = "AllowCloudFrontServicePrincipal"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions = [
      "s3:GetObject"
    ]

    resources = var.create_s3_bucket ? [
      for path in var.cf_oac_allowed_s3_paths : "${aws_s3_bucket.cdn[0].arn}${path}/*"
      ] : [
      for path in var.cf_oac_allowed_s3_paths : "${data.aws_s3_bucket.cdn[0].arn}${path}/*"
    ]

    condition {
      test     = "StringEquals"
      variable = "AWS:SourceArn"

      values = [
        module.cloudfront.cloudfront_distribution_arn
      ]
    }
  }

  dynamic "statement" {
    for_each = var.create_s3_object_lambda ? [1] : []
    content {
      sid = "AllowAccessPointPrincipal"

      principals {
        type        = "AWS"
        identifiers = ["*"]
      }

      actions = [
        "*"
      ]

      resources = var.create_s3_bucket ? [
        "${aws_s3_bucket.cdn[0].arn}", "${aws_s3_bucket.cdn[0].arn}/*"
        ] : [
        "${data.aws_s3_bucket.cdn[0].arn}", "${data.aws_s3_bucket.cdn[0].arn}/*"
      ]

      condition {
        test     = "StringEquals"
        variable = "s3:DataAccessPointAccount"

        values = [
          data.aws_caller_identity.current.account_id
        ]
      }
    }
  }

  dynamic "statement" {
    for_each = var.s3_custom_policies
    content {
      sid = statement.value.sid

      dynamic "principals" {
        for_each = statement.value.principals
        content {
          type        = principals.value.type
          identifiers = principals.value.identifiers
        }
      }

      actions   = statement.value.actions
      resources = statement.value.resources

      dynamic "condition" {
        for_each = statement.value.conditions
        content {
          test     = condition.value.test
          variable = condition.value.variable
          values   = condition.value.values
        }
      }
    }
  }
}

module "cloudfront" {
  source  = "terraform-aws-modules/cloudfront/aws"
  version = "3.4.0"

  aliases = [local.cdn_host_name]

  comment             = "for ${var.service_name}"
  enabled             = var.enabled
  is_ipv6_enabled     = var.is_ipv6_enabled
  price_class         = var.price_class
  retain_on_delete    = var.retain_on_delete
  wait_for_deployment = var.wait_for_deployment

  web_acl_id = var.create_waf_protection ? aws_wafv2_web_acl.cdn[0].arn : null

  create_origin_access_control = true
  origin_access_control = merge(
    {
      "${local.s3_oac_name}" = {
        "description"      = "oac for ${var.service_name}"
        "origin_type"      = "s3"
        "signing_behavior" = "always"
        "signing_protocol" = "sigv4"
      }
    },
    var.create_s3_object_lambda ? {
      "${local.s3_object_lambda_oac_name}" = {
        "description"      = "oac for ${var.service_name} s3 obj lmb"
        "origin_type"      = "s3"
        "signing_behavior" = "always"
        "signing_protocol" = "sigv4"
      }
    } : {}
  )

  origin = merge(
    {
      "${local.s3_origin_name}" = {
        domain_name           = var.create_s3_bucket ? aws_s3_bucket.cdn[0].bucket_regional_domain_name : data.aws_s3_bucket.cdn[0].bucket_regional_domain_name
        origin_access_control = local.s3_oac_name
      }
    },
    var.create_s3_object_lambda ? {
      "${local.s3_object_labmda_origin_name}" = {
        domain_name           = "${module.s3_object_lambda[0].s3_object_lambda_access_point_alias}.s3.ap-northeast-2.amazonaws.com"
        origin_access_control = local.s3_object_lambda_oac_name
      }
    } : {}
  )

  default_cache_behavior = {
    target_origin_id       = local.s3_origin_name
    compress               = var.default_cache_behavior_option.compress
    viewer_protocol_policy = var.default_cache_behavior_option.viewer_protocol_policy

    allowed_methods    = var.default_cache_behavior_option.allowed_methods
    cached_methods     = var.default_cache_behavior_option.cached_methods
    trusted_key_groups = var.create_cloudfront_key ? [module.cloudfront_key[0].cloudfront_key_group_id] : []

    use_forwarded_values       = false
    cache_policy_id            = var.default_cache_behavior_option.cache_policy_id
    origin_request_policy_id   = var.default_cache_behavior_option.origin_request_policy_id
    response_headers_policy_id = var.default_cache_behavior_option.response_headers_policy_id
  }

  ordered_cache_behavior = var.ordered_cache_behavior

  viewer_certificate = {
    acm_certificate_arn      = module.acm.acm_certificate_arn
    ssl_support_method       = "sni-only"
    minimum_protocol_version = "TLSv1.2_2021"
  }

  custom_error_response = var.custom_error_response

  tags = {
    Name = local.cf_name
    Role = "cf"
  }
}

resource "aws_wafv2_web_acl" "cdn" {
  count = var.create_waf_protection ? 1 : 0

  provider    = aws.global
  name        = local.waf_name
  description = "for ${var.service_name}"
  scope       = "CLOUDFRONT"

  default_action {
    allow {}
  }

  rule {
    name     = "AWS-AWSManagedRulesAdminProtectionRuleSet"
    priority = 0

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAdminProtectionRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesAdminProtectionRuleSet"
      sampled_requests_enabled   = true
    }
  }
  rule {
    name     = "AWS-AWSManagedRulesAmazonIpReputationList"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesAmazonIpReputationList"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesAmazonIpReputationList"
      sampled_requests_enabled   = true
    }
  }
  rule {
    name     = "AWS-AWSManagedRulesCommonRuleSet"
    priority = 2

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesCommonRuleSet"
      sampled_requests_enabled   = true
    }
  }
  rule {
    name     = "AWS-AWSManagedRulesKnownBadInputsRuleSet"
    priority = 3

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesKnownBadInputsRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesKnownBadInputsRuleSet"
      sampled_requests_enabled   = true
    }
  }
  rule {
    name     = "AWS-AWSManagedRulesLinuxRuleSet"
    priority = 4

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesLinuxRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesLinuxRuleSet"
      sampled_requests_enabled   = true
    }
  }
  rule {
    name     = "AWS-AWSManagedRulesSQLiRuleSet"
    priority = 5

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesSQLiRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "AWS-AWSManagedRulesSQLiRuleSet"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = false
    metric_name                = "${local.waf_name}-metric"
    sampled_requests_enabled   = false
  }

  lifecycle {
    ignore_changes = [rule]
  }

  tags = {
    Name = local.waf_name
    Role = "cf"
  }
}

module "guardduty" {
  count = var.create_guardduty_protection ? 1 : 0

  source = "git::https://github.com/Ryu0n/terrapo.git//modules/guardduty_s3_malware?ref=v1.0.51"

  name_prefix        = var.name_prefix
  name_prefix_region = var.name_prefix_region
  bucket_name        = local.s3_bucket_name
  object_prefixes    = var.object_prefixes
  tagging_status     = var.tagging_status
}

module "cloudfront_key" {
  count = var.create_cloudfront_key ? 1 : 0

  source = "git::https://github.com/Ryu0n/terrapo.git//modules/cloudfront_key?ref=v1.0.53"

  ssm_cf_private_key_names   = var.ssm_cf_private_key_names
  ssm_cf_public_key_id_names = var.ssm_cf_public_key_id_names
  cf_public_key_name         = var.cf_public_key_name
  cf_key_group_name          = var.cf_key_group_name
}
