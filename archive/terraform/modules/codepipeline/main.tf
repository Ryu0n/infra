data "aws_caller_identity" "current" {}
data "aws_codestarconnections_connection" "github" {
  name = data.aws_caller_identity.current.account_id != "123456789012" ? "peer" : "peer-github"
}

resource "aws_codepipeline" "this" {
  name     = local.codepipeline_name
  role_arn = var.pipeline_role_arn

  pipeline_type = "V2"

  artifact_store {
    location = var.pipeline_bucket_name
    type     = "S3"
  }

  trigger {
    provider_type = "CodeStarSourceConnection"

    git_configuration {
      source_action_name = "Source"

      push {
        branches {
          includes = [var.github_branch]
        }
      }
    }
  }

  stage {
    name = "Source"
    action {
      name     = "Source"
      category = "Source"
      owner    = "AWS"
      provider = "CodeStarSourceConnection"
      version  = "1"

      output_artifacts = ["SourceArtifact"]
      namespace        = "SourceVariables"

      configuration = {
        OutputArtifactFormat = var.source_output_artifact_format
        ConnectionArn        = data.aws_codestarconnections_connection.github.arn
        FullRepositoryId     = var.github_repository
        BranchName           = var.github_branch
        DetectChanges        = true
      }
    }
  }

  stage {
    name = "Build"
    action {
      name     = "Build"
      category = "Build"
      owner    = "AWS"
      provider = "CodeBuild"
      version  = "1"

      input_artifacts  = ["SourceArtifact"]
      output_artifacts = ["BuildArtifact"]
      namespace        = "BuildVariables"

      configuration = {
        ProjectName = aws_codebuild_project.this.name
      }
    }
  }

  stage {
    name = "Deploy"
    dynamic "action" {
      for_each = var.ecs_service_names

      content {
        name     = "Deploy-${action.value}"
        category = "Deploy"
        owner    = "AWS"
        provider = "ECS"
        version  = "1"

        input_artifacts = ["BuildArtifact"]
        namespace       = "DeployVariables-${action.value}"

        configuration = {
          ClusterName       = var.ecs_cluster_name
          ServiceName       = action.value
          FileName          = "imagedefinitions-${action.value}.json"
          DeploymentTimeout = var.deploy_timeout
        }
      }
    }
  }

  tags = {
    Name = local.codepipeline_name
    Role = "cicd"
  }
}

resource "aws_codebuild_project" "this" {
  name                 = local.codebuild_name
  description          = "CodeBuild project for CodePipeline"
  service_role         = var.codebuild_role_arn
  resource_access_role = var.codebuild_role_arn
  build_timeout        = var.build_timeout

  source {
    type      = "CODEPIPELINE"
    buildspec = var.buildspec_path
  }

  environment {
    type         = "LINUX_CONTAINER"
    image        = "aws/codebuild/amazonlinux2-x86_64-standard:5.0"
    compute_type = "BUILD_GENERAL1_SMALL"

    dynamic "environment_variable" {
      for_each = var.environment_variables

      content {
        name  = environment_variable.value.name
        value = environment_variable.value.value
      }
    }
  }

  artifacts {
    type = "CODEPIPELINE"
  }

  logs_config {
    cloudwatch_logs {
      group_name  = ""
      status      = "ENABLED"
      stream_name = ""
    }
  }

  tags = {
    Name = local.codebuild_name
    Role = "cicd"
  }
}

resource "aws_codestarnotifications_notification_rule" "this" {
  detail_type    = "BASIC"
  event_type_ids = var.notification_event_type_ids

  name     = local.notification_name
  resource = aws_codepipeline.this.arn

  tags = {
    "Name" = local.notification_name
    "Role" = "codepipeline-notification-rule"
  }

  target {
    address = var.notification_target_address
    type    = var.notification_target_type
  }
}
