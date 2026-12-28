resource "aws_iam_group" "admin" {
  count = var.create_admin_group ? 1 : 0

  name = "admin"
  path = "/users/"
}

resource "aws_iam_group" "developer" {
  count = var.create_developer_group ? 1 : 0

  name = "developer"
  path = "/users/"
}

resource "aws_iam_group" "ai" {
  count = var.create_ai_group ? 1 : 0

  name = "ai"
  path = "/users/"
}

resource "aws_iam_group" "llmops" {
  count = var.create_llmops_group ? 1 : 0

  name = "llmops"
  path = "/users/"
}

resource "aws_iam_policy" "developer" {
  count = var.create_developer_group ? 1 : 0

  name        = var.developer_policy_name
  description = "A common policy for developer"
  policy = jsonencode({
    "Statement" : [
      {
        "Action" : [
          "iam:ChangePassword",
          "iam:ListUsers",
          "iam:ListVirtualMFADevices",
          "iam:CreateVirtualMFADevice",
          "iam:EnableMFADevice",
          "iam:GetMFADevice",
          "iam:ListMFADevices",
          "iam:ResyncMFADevice",
          "iam:DeactivateMFADevice",
        ],
        "Effect" : "Allow",
        "Resource" : "*",
        "Sid" : "Account"
      },
      {
        "Action" : [
          "sts:*"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "*"
        ],
        "Sid" : "STS"
      },
      {
        "Sid" : "S3",
        "Effect" : "Allow",
        "Action" : [
          "s3:Creat*",
          "s3:Put*",
          "s3:DeleteObjectVersion",
          "s3:DeleteObject",
          "s3:Get*",
          "s3:List*",
          "s3:ListAllMyBuckets"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "Cloudwatch",
        "Effect" : "Allow",
        "Action" : [
          "cloudwatch:Get*",
          "cloudwatch:List*",
          "cloudwatch:Describe*",
          "cloudwatch:GenerateQuery",
          "logs:Describe*",
          "logs:List*",
          "logs:Get*",
          "logs:FilterLogEvents",
          "logs:StartLiveTail",
          "logs:StartQuery",
          "logs:StopLiveTail",
          "logs:StopQuery"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "ECS",
        "Effect" : "Allow",
        "Action" : [
          "ecs:Get*",
          "ecs:List*",
          "ecs:Describe*",
          "ec2:Describe*",
          "ecs:UpdateService*",
          "ecs:UpdateTask*",
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "StepFunctions",
        "Effect" : "Allow",
        "Action" : [
          "states:Get*",
          "states:List*",
          "states:Describe*",
          "states:CreateActivity",
          "states:PublishStateMachineVersion",
          "states:RedriveExecution",
          "states:Send*",
          "states:StartExecution",
          "states:StartSyncExecution",
          "states:StopExecution",
          "states:TestState",
          "states:Update*"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "SQS",
        "Effect" : "Allow",
        "Action" : [
          "sqs:Get*",
          "sqs:List*",
          "sqs:ReceiveMessage",
          "sqs:SendMessage",
          "sqs:DeleteMessage"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "CodePipeline",
        "Effect" : "Allow",
        "Action" : [
          "codepipeline:List*",
          "codepipeline:Get*",
          "codepipeline:EnableStageTransition",
          "codepipeline:DisableStageTransition",
          "codepipeline:PollForJobs",
          "codepipeline:PollForThirdPartyJobs",
          "codepipeline:StartPipelineExecution",
          "codepipeline:StopPipelineExecution",
          "codepipeline:RetryStageExecution",
          "codeartifact:Get*",
          "codeartifact:List*",
          "codeartifact:Describe*",
          "codeartifact:ReadFromRepository"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "SecreatsManager",
        "Effect" : "Allow",
        "Action" : [
          "secretsmanager:Get*",
          "secretsmanager:List*",
          "secretsmanager:DescribeSecret"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "SSM",
        "Effect" : "Allow",
        "Action" : [
          "ssm:Get*",
          "ssm:List*",
          "ssm:Describe*"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "Lambda",
        "Effect" : "Allow",
        "Action" : [
          "lambda:*"
        ],
        "Resource" : ["*"]
      },
      {
        "Sid" : "RDS",
        "Effect" : "Allow",
        "Action" : [
          "rds:Describe*"
        ],
        "Resource" : ["*"]
      },
      {
        "Sid" : "CloudFront",
        "Effect" : "Allow",
        "Action" : [
          "cloudfront:Describe*",
          "cloudfront:List*",
          "cloudfront:Get*",
          "cloudfront:Update*",
          "cloudfront:CreateFunction",
          "acm:ListCertificates",
          "cloudfront-keyvaluestore:*",
          "iam:ListServerCertificates",
          "waf:ListWebACLs",
          "waf:GetWebACL",
          "wafv2:ListWebACLs",
          "wafv2:GetWebACL",
          "kinesis:ListStreams"
        ],
        "Resource" : ["*"]
      },
      {
        "Sid" : "Cloudtrail"
        "Effect" : "Allow",
        "Action" : [
          "cloudtrail:Get*",
          "cloudtrail:Describe*",
          "cloudtrail:List*",
          "cloudtrail:LookupEvents"
        ],
        "Resource" : "*"
      },
      {
        "Sid" : "ECR",
        "Effect" : "Allow",
        "Action" : [
          "ecr:*"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "ELC",
        "Effect" : "Allow",
        "Action" : [
          "elasticache:Describe*",
          "elasticache:Connect",
          "elasticache:List*"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "APIGateway",
        "Effect" : "Allow",
        "Action" : [
          "apigateway:*"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "IAM",
        "Effect" : "Allow",
        "Action" : [
          "iam:ListRoles",
          "iam:ListPolicies",
          "iam:GetPolicy",
          "iam:GetRole",
          "iam:CreateRole",
          "iam:CreatePolicy",
          "iam:CreatePolicyVersion",
          "iam:PassRole"
        ],
        "Resource" : [
          "*"
        ]
      },
      {
        "Sid" : "Cloudformation",
        "Effect" : "Allow",
        "Action" : [
          "cloudformation:*"
        ],
        "Resource" : [
          "*"
        ]
      }
    ],
    "Version" : "2012-10-17"
  })

  lifecycle {
    ignore_changes = [
      policy
    ]
  }
}

resource "aws_iam_policy" "ai" {
  count = var.create_ai_group ? 1 : 0

  name        = var.ai_policy_name
  description = "A common policy for ai"
  policy = jsonencode({
    "Statement" : [
      {
        "Action" : [
          "iam:ChangePassword",
          "iam:ListUsers",
          "iam:ListVirtualMFADevices",
          "iam:CreateVirtualMFADevice",
          "iam:EnableMFADevice",
          "iam:GetMFADevice",
          "iam:ListMFADevices",
          "iam:ResyncMFADevice",
          "iam:DeactivateMFADevice",
        ],
        "Effect" : "Allow",
        "Resource" : "*",
        "Sid" : "Account"
      },
      {
        "Action" : [
          "sts:*"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "*"
        ],
        "Sid" : "STS"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "s3:ListAllMyBuckets"
        ],
        "Resource" : "*"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "s3:ListBucket",
          "s3:GetBucketLocation"
        ],
        "Resource" : "arn:aws:s3:::prd-apn2-palette-s3-data"
      },
      {
        "Effect" : "Allow",
        "Action" : [
          "s3:GetObject",
          "s3:PutObject",
          "s3:DeleteObject"
        ],
        "Resource" : "arn:aws:s3:::prd-apn2-palette-s3-data/palette/cli-outputs*"
      }
    ],
    "Version" : "2012-10-17"
  })
  lifecycle {
    ignore_changes = [
      policy
    ]
  }
}

resource "aws_iam_policy" "llmops" {
  count = var.create_llmops_group ? 1 : 0

  name        = var.llmops_policy_name
  description = "A common policy for llmops"
  policy = jsonencode({
    "Statement" : [
      {
        "Sid" : "Account"
        "Action" : [
          "iam:ChangePassword",
          "iam:ListUsers",
          "iam:ListVirtualMFADevices",
          "iam:CreateVirtualMFADevice",
          "iam:EnableMFADevice",
          "iam:GetMFADevice",
          "iam:ListMFADevices",
          "iam:ResyncMFADevice",
          "iam:DeactivateMFADevice",
        ],
        "Effect" : "Allow",
        "Resource" : "*",
      },
      {
        "Sid" : "STS"
        "Action" : [
          "sts:*"
        ],
        "Effect" : "Allow",
        "Resource" : [
          "*"
        ],
      },
      {
        "Sid" : "Lambda",
        "Effect" : "Allow",
        "Action" : [
          "lambda:*"
        ],
        "Resource" : ["*"]
      },
      {
        "Sid" : "StepFunctions",
        "Effect" : "Allow",
        "Action" : [
          "lambda:*"
        ],
        "Resource" : ["*"]
      },
      {
        "Sid" : "S3",
        "Effect" : "Allow",
        "Action" : [
          "s3:*"
        ],
        "Resource" : ["*"]
      },
      {
        "Sid" : "Cloudwatch",
        "Effect" : "Allow",
        "Action" : [
          "cloudwatch:BatchGet*",
          "cloudwatch:Describe*",
          "cloudwatch:GenerateQuery",
          "cloudwatch:Get*",
          "cloudwatch:List*",
          "logs:Get*",
          "logs:List*",
          "logs:StartQuery",
          "logs:StopQuery",
          "logs:Describe*",
          "logs:TestMetricFilter",
          "logs:FilterLogEvents",
          "logs:StartLiveTail",
          "logs:StopLiveTail",
        ],
        "Resource" : ["*"]
      },
    ],
    "Version" : "2012-10-17"
  })
  lifecycle {
    ignore_changes = [
      policy
    ]
  }
}

resource "aws_iam_group_policy_attachment" "admin" {
  count = var.create_admin_group ? 1 : 0

  group      = aws_iam_group.admin[0].name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

resource "aws_iam_group_policy_attachment" "developer" {
  count = var.create_developer_group ? 1 : 0

  group      = aws_iam_group.developer[0].name
  policy_arn = aws_iam_policy.developer[0].arn
}

resource "aws_iam_group_policy_attachment" "developer_readonly" {
  count = var.create_developer_group ? 1 : 0

  group      = aws_iam_group.developer[0].name
  policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "ai" {
  count = var.create_ai_group ? 1 : 0

  group      = aws_iam_group.ai[0].name
  policy_arn = aws_iam_policy.ai[0].arn
}

resource "aws_iam_group_policy_attachment" "ai_codeartifact" {
  count = var.create_ai_group ? 1 : 0

  group      = aws_iam_group.ai[0].name
  policy_arn = "arn:aws:iam::aws:policy/AWSCodeArtifactReadOnlyAccess"
}

resource "aws_iam_group_policy_attachment" "llmops" {
  count = var.create_llmops_group ? 1 : 0

  group      = aws_iam_group.llmops[0].name
  policy_arn = aws_iam_policy.llmops[0].arn
}

resource "aws_iam_group_policy_attachment" "llmops_bedrock" {
  count = var.create_llmops_group ? 1 : 0

  group      = aws_iam_group.llmops[0].name
  policy_arn = "arn:aws:iam::aws:policy/AmazonBedrockFullAccess"
}

locals {
  iam_user_info = {
    for user_key, user_value in var.users_info : user_key => {
      init_password = aws_iam_user_login_profile.this[user_key].password
      create_date   = aws_iam_access_key.this[user_key].create_date
      access_key_id = aws_iam_access_key.this[user_key].id
      secret_key    = aws_iam_access_key.this[user_key].secret
    }
  }
}

resource "aws_iam_user" "this" {
  for_each = var.users_info

  name = each.key
  path = "/"

  tags = {
    "Name" = each.key
    "Role" = each.value.groups[0]
  }
}

resource "aws_iam_access_key" "this" {
  for_each = var.users_info
  user     = aws_iam_user.this[each.key].name
}

resource "aws_iam_user_login_profile" "this" {
  for_each = var.users_info

  user                    = aws_iam_user.this[each.key].name
  password_reset_required = true

  lifecycle {
    ignore_changes = [
      password_reset_required
    ]
  }
}

resource "aws_iam_user_group_membership" "this" {
  for_each = var.users_info

  user   = aws_iam_user.this[each.key].name
  groups = each.value.groups
}
