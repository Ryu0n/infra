# data source to get the current AWS Account ID and Region
data "aws_caller_identity" "current" {}
data "aws_region" "current" {}
data "aws_ssm_parameter" "github_pat" {
  name = var.github_pat_ssm_parameter_name
  with_decryption = true
}

resource "aws_codebuild_source_credential" "github_cred" {
  auth_type   = "PERSONAL_ACCESS_TOKEN"
  server_type = "GITHUB"
  token       = data.aws_ssm_parameter.github_pat.value
}

resource "aws_iam_role" "this" {
  name        = "${var.github_owner}-build"
  description = "role to be used by CodeBuild, CodePipeline, EventTarget, and EventRule related to ${var.github_owner}-build for CI/CD"
  tags = var.tags

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Sid"   : "",
      "Effect": "Allow",
      "Principal": {
        "Service": [
          "codebuild.amazonaws.com",
          "codepipeline.amazonaws.com",
          "events.amazonaws.com"
        ]
      },
      "Action": "sts:AssumeRole"
    }
  ]
}
EOF

  # inline_policy {}  ### not recommended
  # managed_policy_arns = []  ### not recommended

  # force_detach_policies = true  ### use this when destroy failed
}

resource "aws_iam_role_policy" "codebuild_logs_policy" {
  name = "CodeBuildCloudWatchLogsPolicy"
  role = aws_iam_role.this.id

  # CodeBuild가 로그 그룹과 스트림을 생성하고 로그를 쓸 수 있는 권한 부여
  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents"
        ],
        # 동적으로 현재 계정 ID와 리전의 모든 CodeBuild 로그 그룹에 대한 권한을 부여
        Resource = [
          "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/codebuild/*",
          "arn:aws:logs:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:log-group:/aws/codebuild/*:*"
        ]
      }
    ]
  })
}

resource "aws_codebuild_project" "project" {
  count        = length(var.github_repos) > 0 ? length(var.github_repos) : 0
  name         = "${var.github_owner}-${replace(var.github_repos[count.index], ".", "-")}-runner"
  service_role = aws_iam_role.this.arn
  description  = "Build project for ${var.github_owner}/${var.github_repos[count.index]} repository"

  artifacts {
    type = "NO_ARTIFACTS"
  }

  environment {
    compute_type                = var.build_compute_type
    image                       = var.build_image
    type                        = "LINUX_CONTAINER"
    image_pull_credentials_type = "CODEBUILD"
  }

  source {
    type     = "GITHUB"
    location = "https://github.com/${var.github_owner}/${var.github_repos[count.index]}.git"

    auth {
      type     = "OAUTH"
      resource = aws_codebuild_source_credential.github_cred.arn
    }
  }

  tags = var.tags
}

resource "aws_codebuild_webhook" "webhook" {
  count        = length(var.github_repos) > 0 ? length(var.github_repos) : 0
  project_name = aws_codebuild_project.project[count.index].name
  build_type   = "BUILD"

  filter_group {
    filter {
      type    = "EVENT"
      pattern = "WORKFLOW_JOB_QUEUED"
    }
  }
}
