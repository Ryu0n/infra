data "aws_caller_identity" "current" {}

resource "aws_iam_role" "doppler" {
  name               = local.doppler_role_name
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
        "Effect": "Allow",
        "Principal": {
            "AWS": "arn:aws:iam::299900769157:root"
        },
        "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name = local.doppler_role_name
    Role = "doppler"
  }
}

## GitHub
resource "aws_iam_role" "github_actions" {
  name               = local.github_actions_role_name
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Federated": "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
      },
      "Action": "sts:AssumeRoleWithWebIdentity",
      "Condition": {
        "StringEquals": {
          "token.actions.githubusercontent.com:aud": "sts.amazonaws.com"
        },
        "StringLike": {
          "token.actions.githubusercontent.com:sub": "repo:Ryu0n/*"
        }
      }
    }
  ]
}
EOF

  tags = {
    Name = local.github_actions_role_name
    Role = "github_actions"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "github_actions" {
  role_name = aws_iam_role.github_actions.name
  policy_arns = [
    "arn:aws:iam::aws:policy/AWSLambda_FullAccess",
    "arn:aws:iam::aws:policy/AmazonSSMReadOnlyAccess",
    "arn:aws:iam::aws:policy/AWSCodeArtifactReadOnlyAccess",
    aws_iam_policy.github_actions.arn
  ]
}

resource "aws_iam_policy" "github_actions" {
  name = local.github_actions_policy_name
  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ecr:GetAuthorizationToken",
        ]
        Effect   = "Allow"
        Resource = "*"
      }
    ]
  })

  tags = {
    Name = local.github_actions_policy_name
    Role = "github_actions"
  }
}

## Telemetry
resource "aws_iam_role" "telemetry" {
  name               = local.telemetry_role_name
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
        "Effect": "Allow",
        "Principal": {
            "AWS": [
              "arn:aws:iam::123456789012:role/prd-peer-role-telemetry",
              "arn:aws:iam::123456789012:role/utils-node-group-eks-node-group-20240718023421262300000002"
            ]
        },
        "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name = local.telemetry_role_name
    Role = "telemetry"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "telemetry" {
  role_name   = aws_iam_role.telemetry.name
  policy_arns = [aws_iam_policy.telemetry.arn]
}

resource "aws_iam_policy" "telemetry" {
  name   = local.telemetry_policy_name
  policy = data.aws_iam_policy_document.telemetry.json

  tags = {
    Name = local.telemetry_policy_name
    Role = "telemetry"
  }
}

data "aws_iam_policy_document" "telemetry" {
  statement {
    sid    = "STS"
    effect = "Allow"
    actions = [
      "sts:AssumeRole"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "EC2"
    effect = "Allow"
    actions = [
      "ec2:Describe*",
      "tag:GetResources"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "CloudWatch"
    effect = "Allow"
    actions = [
      "cloudwatch:ListMetrics",
      "cloudwatch:GetMetricData",
      "cloudwatch:GetMetricStatistics",
      "cloudwatch:DescribeAlarms",
      "oam:Get*",
      "oam:List*"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "CloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:DescribeLogGroups",
      "logs:DescribeLogStreams",
      "logs:GetLogGroupFields",
      "logs:GetLogRecord",
      "logs:GetLogEvents",
      "logs:GetQueryResults",
      "logs:StopQuery",
      "logs:StartQuery"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "ECS"
    effect = "Allow"
    actions = [
      "ecs:ListClusters",
      "ecs:ListTasks",
      "ecs:DescribeTasks",
      "ecs:DescribeContainerInstances",
      "ecs:DescribeClusters",
      "ecs:DescribeServices",
      "ecs:DescribeTaskSets",
      "ecs:ListServices",
      "ecs:DescribeTaskDefinition"
    ]
    resources = [
      "*"
    ]
  }
}

# codepipeline
resource "aws_s3_bucket" "codepipeline" {
  bucket = local.codepipeline_bucket_name
  tags = {
    Name = local.codepipeline_bucket_name
    Role = "codepipeline"
  }
}

resource "aws_iam_role" "codebuild" {
  name               = local.codebuild_role_name
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "codebuild.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name = local.codebuild_role_name
    Role = "codebuild"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "codebuild" {
  role_name = aws_iam_role.codebuild.name
  policy_arns = [
    aws_iam_policy.codebuild.arn,
    aws_iam_policy.codepipeline.arn
  ]
}

resource "aws_iam_policy" "codebuild" {
  name   = local.codebuild_policy_name
  policy = data.aws_iam_policy_document.codebuild.json

  tags = {
    Name = local.codebuild_policy_name
    Role = "codebuild"
  }
}

data "aws_iam_policy_document" "codebuild" {
  statement {
    sid    = "SSM"
    effect = "Allow"
    actions = [
      "ssm:GetParameters"
    ]
    resources = ["*"]
  }
  statement {
    sid    = "CloudWatchLogs"
    effect = "Allow"
    actions = [
      "logs:CreateLogGroup",
      "logs:CreateLogStream",
      "logs:PutLogEvents"
    ]
    resources = [
      "arn:aws:logs:*:${data.aws_caller_identity.current.account_id}:log-group:/aws/codebuild/${var.env}*"
    ]
  }
  statement {
    sid    = "S3"
    effect = "Allow"
    actions = [
      "s3:PutObject",
      "s3:GetObject",
      "s3:GetObjectVersion",
      "s3:GetBucketAcl",
      "s3:GetBucketLocation"
    ]
    resources = [
      aws_s3_bucket.codepipeline.arn
    ]
  }
  statement {
    sid    = "CodeBuild"
    effect = "Allow"
    actions = [
      "codebuild:CreateReportGroup",
      "codebuild:CreateReport",
      "codebuild:UpdateReport",
      "codebuild:BatchPutTestCases",
      "codebuild:BatchPutCodeCoverages"
    ]
    resources = [
      "arn:aws:codebuild:*:${data.aws_caller_identity.current.account_id}:report-group/${var.env}*"
    ]
  }
}

resource "aws_iam_role" "codepipeline" {
  name               = local.codepipeline_role_name
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": "codepipeline.amazonaws.com"
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name = local.codepipeline_role_name
    Role = "codepipeline"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "codepipeline" {
  role_name   = aws_iam_role.codepipeline.name
  policy_arns = [aws_iam_policy.codepipeline.arn]
}

resource "aws_iam_policy" "codepipeline" {
  name   = local.codepipeline_policy_name
  policy = data.aws_iam_policy_document.codepipeline.json

  tags = {
    Name = local.codepipeline_policy_name
    Role = "codepipeline"
  }
}

data "aws_iam_policy_document" "codepipeline" {
  statement {
    sid    = "IAM"
    effect = "Allow"
    actions = [
      "iam:PassRole"
    ]
    resources = [
      "*"
    ]
    condition {
      test     = "StringEqualsIfExists"
      variable = "iam:PassedToService"
      values = [
        "ecs-tasks.amazonaws.com"
      ]
    }
  }
  statement {
    sid    = "CodeStar"
    effect = "Allow"
    actions = [
      "codestar-connections:UseConnection"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "STS"
    effect = "Allow"
    actions = [
      "sts:GetServiceBearerToken"
    ]
    resources = [
      "*"
    ]
    condition {
      test     = "StringEquals"
      variable = "sts:AWSServiceName"
      values = [
        "codeartifact.amazonaws.com"
      ]
    }
  }
  statement {
    sid    = "CodeArtifact"
    effect = "Allow"
    actions = [
      "codeartifact:GetAuthorizationToken",
      "codeartifact:GetRepositoryEndpoint",
      "codeartifact:ReadFromRepository"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "CodeCommit"
    effect = "Allow"
    actions = [
      "codecommit:CancelUploadArchive",
      "codecommit:GetBranch",
      "codecommit:GetCommit",
      "codecommit:GetRepository",
      "codecommit:GetUploadArchiveStatus",
      "codecommit:UploadArchive"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "Codebuild"
    effect = "Allow"
    actions = [
      "codebuild:BatchGetBuilds",
      "codebuild:StartBuild",
      "codebuild:BatchGetBuildBatches",
      "codebuild:StartBuildBatch"
    ]
    resources = [
      "arn:aws:codebuild:*:${data.aws_caller_identity.current.account_id}:project/${var.env}*"
    ]
  }
  statement {
    sid    = "CodeDeploy"
    effect = "Allow"
    actions = [
      "codedeploy:CreateDeployment",
      "codedeploy:GetApplication",
      "codedeploy:GetApplicationRevision",
      "codedeploy:GetDeployment",
      "codedeploy:GetDeploymentConfig",
      "codedeploy:RegisterApplicationRevision"
    ]
    resources = [
      "arn:aws:codedeploy:*:${data.aws_caller_identity.current.account_id}:application:${var.env}*"
    ]
  }
  statement {
    effect = "Allow"
    actions = [
      "cloudwatch:*",
      "s3:*",
      "sns:*",
      "logs:*",
      "sqs:*",
      "ecs:*"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "Lambda"
    effect = "Allow"
    actions = [
      "lambda:InvokeFunction",
      "lambda:ListFunctions"
    ]
    resources = [
      "*"
    ]
  }
  statement {
    sid    = "ECR"
    effect = "Allow"
    actions = [
      "ecr:DescribeImages",
      "ecr:GetAuthorizationToken",
      "ecr:BatchGetImage",
      "ecr:BatchCheckLayerAvailability",
      "ecr:CompleteLayerUpload",
      "ecr:GetDownloadUrlForLayer",
      "ecr:InitiateLayerUpload",
      "ecr:PutImage",
      "ecr:UploadLayerPart"
    ]
    resources = [
      "*"
    ]
  }
}

## Slack chatbot
resource "aws_sns_topic" "this" {
  name = local.topic_name
}

data "aws_iam_policy_document" "sns" {
  statement {
    sid     = "SNS"
    actions = ["sns:Publish"]

    principals {
      type = "Service"
      identifiers = [
        "codestar-notifications.amazonaws.com",
        "cloudwatch.amazonaws.com",
        "chatbot.amazonaws.com"
      ]
    }

    resources = [aws_sns_topic.this.arn]
  }
}

resource "aws_sns_topic_policy" "default" {
  arn    = aws_sns_topic.this.arn
  policy = data.aws_iam_policy_document.sns.json
}

resource "aws_chatbot_slack_channel_configuration" "this" {
  configuration_name = local.chatbot_configuration_name
  iam_role_arn       = aws_iam_role.chatbot.arn
  slack_channel_id   = var.slack_channel_id
  slack_team_id      = var.slack_workspace_id

  guardrail_policy_arns = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
  sns_topic_arns        = [aws_sns_topic.this.arn]
  logging_level         = var.logging_level

  lifecycle {
    ignore_changes = [sns_topic_arns]
  }
}

resource "aws_iam_role" "chatbot" {
  name               = local.chatbot_role_name
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Effect": "Allow",
      "Principal": {
        "Service": [
          "chatbot.amazonaws.com",
          "cloudwatch.amazonaws.com"
        ]
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  tags = {
    Name = local.chatbot_role_name
    Role = "chatbot"
  }
}

resource "aws_iam_role_policy_attachments_exclusive" "chatbot" {
  role_name = aws_iam_role.chatbot.name
  policy_arns = [
    "arn:aws:iam::aws:policy/AWSResourceExplorerReadOnlyAccess",
    aws_iam_policy.chatbot.arn
  ]
}

resource "aws_iam_policy" "chatbot" {
  name   = local.chatbot_policy_name
  path   = "/"
  policy = data.aws_iam_policy_document.chatbot.json

  tags = {
    Name = local.chatbot_policy_name
    Role = "chatbot"
  }
}

data "aws_iam_policy_document" "chatbot" {
  statement {
    sid    = "CloudWatch"
    effect = "Allow"
    actions = [
      "cloudwatch:Describe*",
      "cloudwatch:Get*",
      "cloudwatch:List*",
      "SNS:Publish"
    ]
    resources = ["*"]
  }
}

## Logs
resource "aws_s3_bucket" "logs" {
  bucket        = local.log_bucket_name
  force_destroy = true

  tags = {
    Name = local.log_bucket_name
    Role = "logs"
  }
}

resource "aws_s3_bucket_policy" "logs" {
  bucket = aws_s3_bucket.logs.id
  policy = data.aws_iam_policy_document.logs.json
  lifecycle {
    ignore_changes = [policy]
  }
}

data "aws_iam_policy_document" "logs" {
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
    resources = [aws_s3_bucket.logs.arn]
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
    resources = ["${aws_s3_bucket.logs.arn}/*/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]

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
    resources = ["${aws_s3_bucket.logs.arn}/*/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]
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
    resources = ["${aws_s3_bucket.logs.arn}/*/AWSLogs/${data.aws_caller_identity.current.account_id}/*"]

    condition {
      test     = "StringEquals"
      variable = "aws:SourceAccount"
      values   = [data.aws_caller_identity.current.account_id]
    }
  }
}

resource "aws_cloudtrail" "this" {
  depends_on = [aws_s3_bucket_policy.logs]

  name                  = local.cloudtrail_name
  s3_bucket_name        = aws_s3_bucket.logs.id
  s3_key_prefix         = "cloudtrail"
  enable_logging        = var.enable_logging
  is_multi_region_trail = var.is_multi_region_trail

  event_selector {
    read_write_type                  = "All"
    include_management_events        = true
    exclude_management_event_sources = ["kms.amazonaws.com", "rdsdata.amazonaws.com"]
  }

  tags = {
    Name = local.cloudtrail_name
    Role = "cloudtrail"
  }
}
