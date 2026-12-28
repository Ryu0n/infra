resource "aws_sns_topic" "this" {
  name = var.topic_name
}

data "aws_iam_policy_document" "this" {
  statement {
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
  policy = data.aws_iam_policy_document.this.json
}

resource "awscc_chatbot_slack_channel_configuration" "this" {
  configuration_name = var.configuration_name
  iam_role_arn       = awscc_iam_role.this.arn
  slack_channel_id   = var.slack_channel_id
  slack_workspace_id = var.slack_workspace_id

  guardrail_policies = ["arn:aws:iam::aws:policy/ReadOnlyAccess"]
  sns_topic_arns     = [aws_sns_topic.this.arn]
  logging_level      = var.logging_level

  lifecycle {
    ignore_changes = [sns_topic_arns]
  }
}

resource "awscc_iam_role" "this" {
  role_name = var.chatbot_iam_role_name
  assume_role_policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = "sts:AssumeRole"
        Effect = "Allow"
        Sid    = ""
        Principal = {
          Service = [
            "chatbot.amazonaws.com",
            "cloudwatch.amazonaws.com"
          ]
        }
      },
    ]
  })
  managed_policy_arns = [
    "arn:aws:iam::aws:policy/AWSResourceExplorerReadOnlyAccess"
  ]
}

resource "awscc_iam_role_policy" "this" {
  policy_name = var.chatbot_iam_policy_name
  role_name   = awscc_iam_role.this.id
  policy_document = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "cloudwatch:Describe*",
          "cloudwatch:Get*",
          "cloudwatch:List*",
          "SNS:Publish"
        ]
        Resource = "*"
      }
    ]
  })
}
