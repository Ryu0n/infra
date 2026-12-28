data "aws_caller_identity" "current" {}

resource "aws_cloudtrail" "this" {
  depends_on = [aws_s3_bucket_policy.this]

  name                  = var.cloudtrail_name
  s3_bucket_name        = aws_s3_bucket.this.id
  s3_key_prefix         = "cloudtrail"
  enable_logging        = var.enable_logging
  is_multi_region_trail = var.is_multi_region_trail

  event_selector {
    read_write_type                  = "All"
    include_management_events        = true
    exclude_management_event_sources = ["kms.amazonaws.com", "rdsdata.amazonaws.com"]
  }

  tags = {
    Name = var.cloudtrail_name
    Role = "cloudtrail"
  }
}

resource "aws_s3_bucket" "this" {
  bucket        = var.bucket_name
  force_destroy = true

  tags = {
    Name = var.bucket_name
    Role = "logs"
  }
}

resource "aws_s3_bucket_policy" "this" {
  bucket = aws_s3_bucket.this.id
  policy = data.aws_iam_policy_document.this.json
  lifecycle {
    ignore_changes = [policy]
  }
}

data "aws_iam_policy_document" "this" {
  statement {
    sid    = "AWSAclCheck"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = [
        "cloudtrail.amazonaws.com",
        "delivery.logs.amazonaws.com",
        "elasticloadbalancing.amazonaws.com",
        "s3.amazonaws.com"
      ]
    }

    actions   = ["s3:GetBucketAcl"]
    resources = [aws_s3_bucket.this.arn]
  }

  statement {
    sid    = "AWSWrite"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = [
        "cloudtrail.amazonaws.com",
        "delivery.logs.amazonaws.com",
        "elasticloadbalancing.amazonaws.com",
        "s3.amazonaws.com"
      ]
    }

    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.this.arn}/*/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]

    condition {
      test     = "StringEquals"
      variable = "s3:x-amz-acl"
      values   = ["bucket-owner-full-control"]
    }
  }

  statement {
    sid    = "AWSELBPolicy"
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        "arn:aws:iam::600734575887:root"
      ]
    }

    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.this.arn}/*/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]
  }
  statement {
    sid    = "AWSS3Policy"
    effect = "Allow"

    principals {
      type = "Service"
      identifiers = [
        "logging.s3.amazonaws.com"
      ]
    }

    actions   = ["s3:PutObject"]
    resources = ["${aws_s3_bucket.this.arn}/*/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}
