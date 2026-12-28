data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

data "aws_s3_bucket" "selected" {
  bucket = var.s3_bucket_name
}

resource "aws_s3_access_point" "this" {
  bucket = data.aws_s3_bucket.selected.id
  name   = var.s3_access_point_name
  policy = data.aws_iam_policy_document.access_point.json
}

data "aws_iam_policy_document" "access_point" {
  statement {
    sid = "AllowCloudFrontServicePrincipal"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions = [
      "s3:*"
    ]

    resources = [
      "arn:aws:s3:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:accesspoint/${var.s3_access_point_name}",
      "arn:aws:s3:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:accesspoint/${var.s3_access_point_name}/object/*"
    ]

    condition {
      test     = "ForAnyValue:StringEquals"
      variable = "aws:CalledVia"

      values = [
        "s3-object-lambda.amazonaws.com"
      ]
    }
  }
}

resource "aws_s3control_object_lambda_access_point" "this" {
  name = var.s3_object_lambda_access_point_name

  configuration {
    supporting_access_point = aws_s3_access_point.this.arn
    allowed_features        = var.s3_object_lambda_allowed_features

    transformation_configuration {
      actions = ["GetObject"]

      content_transformation {
        aws_lambda {
          function_arn = var.lambda_function_arn
        }
      }
    }
  }
}

resource "aws_s3control_object_lambda_access_point_policy" "this" {
  name = aws_s3control_object_lambda_access_point.this.name

  policy = data.aws_iam_policy_document.object_lambda.json
}

data "aws_iam_policy_document" "object_lambda" {
  statement {
    sid = "AllowCloudFrontServicePrincipal"

    principals {
      type        = "Service"
      identifiers = ["cloudfront.amazonaws.com"]
    }

    actions = [
      "s3-object-lambda:Get*"
    ]

    resources = [aws_s3control_object_lambda_access_point.this.arn]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceArn"

      values = [
        var.cloudfront_distribution_arn
      ]
    }
  }
}
