data "aws_caller_identity" "current" {}
data "aws_region" "current" {}

resource "aws_ecr_repository" "this" {
  name                 = var.repository_name
  image_tag_mutability = var.repository_image_tag_mutability

  image_scanning_configuration {
    scan_on_push = true
  }

  tags = {
    Name = var.repository_name
  }
}

resource "aws_ecr_repository_policy" "this" {
  repository = aws_ecr_repository.this.name
  policy     = data.aws_iam_policy_document.ecr.json
}

data "aws_iam_policy_document" "ecr" {
  statement {
    sid    = "LabmdaECRImageRetrievalPolicy"
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["lambda.amazonaws.com"]
    }

    actions = [
      "ecr:GetDownloadUrlForLayer",
      "ecr:DeleteRepositoryPolicy",
      "ecr:BatchGetImage",
      "ecr:GetRepositoryPolicy",
      "ecr:SetRepositoryPolicy"
    ]

    condition {
      test     = "StringLike"
      variable = "aws:sourceArn"
      values   = ["arn:aws:lambda:*:${data.aws_caller_identity.current.account_id}:function:*"]
    }
  }
  statement {
    sid    = "InitECRRepository"
    effect = "Allow"

    principals {
      type = "AWS"
      identifiers = [
        data.aws_caller_identity.current.account_id,
        "466499031047"
      ]
    }

    actions = [
      "ecr:CreateRepository",
      "ecr:GetAuthorizationToken",
      "ecr:BatchCheckLayerAvailability",
      "ecr:PutImage",
      "ecr:InitiateLayerUpload",
      "ecr:UploadLayerPart",
      "ecr:CompleteLayerUpload"
    ]
  }
}

resource "aws_ecr_lifecycle_policy" "this" {
  repository = aws_ecr_repository.this.name

  policy = <<EOF
{
    "rules": [
        {
            "rulePriority": 1,
            "description": "Keep last 5 images",
            "selection": {
                "tagStatus": "any",
                "countType": "imageCountMoreThan",
                "countNumber": 5
            },
            "action": {
                "type": "expire"
            }
        }
    ]
}
EOF
}

resource "null_resource" "init_image" {
  provisioner "local-exec" {
    command = <<EOT
    aws ecr get-login-password --region ${data.aws_region.current.name} | docker login --username AWS --password-stdin ${data.aws_caller_identity.current.account_id}.dkr.ecr.${data.aws_region.current.name}.amazonaws.com
    docker pull busybox:latest
    docker tag busybox:latest ${aws_ecr_repository.this.repository_url}:latest
    docker push ${aws_ecr_repository.this.repository_url}:latest
    EOT
  }
}

module "lambda" {
  depends_on = [null_resource.init_image]
  source     = "terraform-aws-modules/lambda/aws"
  version    = "7.15.0"

  function_name = var.lambda_name
  description   = var.lambda_description

  create_package = false

  image_uri    = "${aws_ecr_repository.this.repository_url}:latest"
  package_type = "Image"

  ephemeral_storage_size = var.lambda_storage_size
  memory_size            = var.lambda_memory_size
  timeout                = var.lambda_timeout

  attach_policies    = var.lambda_attach_policies
  policies           = var.lambda_policies
  number_of_policies = length(var.lambda_policies)
}

resource "aws_iam_policy" "lambda_custom" {
  count       = var.lambda_custom_policy_name != null ? 1 : 0
  name        = var.lambda_custom_policy_name
  description = "custom lambda policy for ${var.lambda_name}"
  policy      = var.lambda_custom_policy_json
}

resource "aws_iam_role_policy_attachment" "lambda_custom" {
  count      = var.lambda_custom_policy_name != null ? 1 : 0
  role       = module.lambda.lambda_role_name
  policy_arn = aws_iam_policy.lambda_custom[0].arn
}

data "aws_iam_policy_document" "github_actions" {
  statement {
    effect = "Allow"

    actions = [
      "ecr:*"
    ]

    resources = [
      aws_ecr_repository.this.arn
    ]
  }
}

locals {
  github_actions_inline_policy_name = join("", [regex("^(.*?)role-github-actions$", var.iam_role_github_actions_name)[0], "inline-policy-${var.function_name}"])
}

resource "aws_iam_role_policy" "github_actions" {
  name   = local.github_actions_inline_policy_name
  role   = var.iam_role_github_actions_name
  policy = data.aws_iam_policy_document.github_actions.json
}
