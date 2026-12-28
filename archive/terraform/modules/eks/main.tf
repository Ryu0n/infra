module "iam_assumable_role_ebs_csi" {
  source                        = "terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc"
  version                       = "4.7.0"
  create_role                   = true
  role_name                     = "${var.cluster_name}-ebs-csi-role"
  provider_url                  = module.eks.cluster_oidc_issuer_url
  oidc_fully_qualified_subjects = ["system:serviceaccount:${local.ebs_csi_service_account_namespace}:${local.ebs_csi_service_account_name}"]
}

module "iam_assumable_role_efs_csi" {
  source                        = "terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc"
  version                       = "4.7.0"
  create_role                   = true
  role_name                     = "${var.cluster_name}-efs-csi-role"
  provider_url                  = module.eks.cluster_oidc_issuer_url
  oidc_fully_qualified_subjects = ["system:serviceaccount:${local.efs_csi_service_account_namespace}:${local.efs_csi_service_account_name}"]
}

module "iam_assumable_role_external_dns" {
  source                        = "terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc"
  version                       = "4.7.0"
  create_role                   = true
  role_name                     = "${var.cluster_name}-external-dns-role"
  provider_url                  = module.eks.cluster_oidc_issuer_url
  oidc_fully_qualified_subjects = ["system:serviceaccount:kube-system:external-dns"]
}

resource "aws_iam_role_policy" "efs_csi_role_policy" {
  name = "${var.cluster_name}-efs-csi-role-policy"
  role = module.iam_assumable_role_efs_csi.iam_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "elasticfilesystem:DescribeAccessPoints",
          "elasticfilesystem:DescribeFileSystems",
          "elasticfilesystem:DescribeMountTargets",
          "elasticfilesystem:CreateAccessPoint",
          "elasticfilesystem:TagResource",
          "elasticfilesystem:DeleteAccessPoint",
          "ec2:DescribeAvailabilityZones",
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy" "ebs_csi_role_policy" {
  name = "${var.cluster_name}-ebs-csi-role-policy"
  role = module.iam_assumable_role_ebs_csi.iam_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ec2:CreateVolume",
          "ec2:DeleteVolume",
          "ec2:AttachVolume",
          "ec2:DetachVolume",
          "ec2:DescribeVolumes",
          "ec2:CreateTags",
          "ec2:DeleteTags",
          "ec2:CreateSnapshot",
          "ec2:AttachVolume",
          "ec2:DetachVolume",
          "ec2:ModifyVolume",
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeInstances",
          "ec2:DescribeSnapshots",
          "ec2:DescribeTags",
          "ec2:DescribeVolumes",
          "ec2:DescribeVolumesModifications",
          "ec2:CreateTags",
          "ec2:DeleteTags",
          "ec2:CreateVolume"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}

resource "aws_iam_role_policy" "external_dns_role_policy" {
  name = "${var.cluster_name}-external-dns-role-policy"
  role = module.iam_assumable_role_external_dns.iam_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "route53:ChangeResourceRecordSets",
          "route53:ListResourceRecordSets",
          "route53:GetChange",
          "route53:ListHostedZones",
          "route53:ListHostedZonesByName",
        ]
        Effect   = "Allow"
        Resource = "*"
      },
    ]
  })
}


module "eks" {
  source  = "terraform-aws-modules/eks/aws"
  version = "20.12.0"

  # Cluster specifications
  cluster_name                             = var.cluster_name
  cluster_version                          = var.cluster_version
  cluster_endpoint_public_access           = true
  cluster_endpoint_private_access          = false
  cluster_enabled_log_types                = []
  enable_cluster_creator_admin_permissions = true

  node_security_group_additional_rules = {
    eks_cluster_nodeport = {
      description = "Allow all traffic from the EKS cluster to the nodes (only NodePort)"
      from_port   = 30000
      to_port     = 32767
      protocol    = "tcp"
      type        = "ingress"
      cidr_blocks = ["0.0.0.0/0"]
    }
  }

  cluster_addons = {
    coredns = {
      most_recent = true
    }
    kube-proxy = {
      most_recent = true
    }
    vpc-cni = {
      most_recent = true
    }
    aws-ebs-csi-driver = {
      service_account_role_arn = module.iam_assumable_role_ebs_csi.iam_role_arn
      most_recent              = true
    }
    aws-efs-csi-driver = {
      service_account_role_arn = module.iam_assumable_role_efs_csi.iam_role_arn
      most_recent              = true
    }
  }

  # VPC & Subnets
  vpc_id                      = var.vpc_id
  subnet_ids                  = var.subnet_ids
  control_plane_subnet_ids    = var.subnet_ids
  create_cloudwatch_log_group = var.create_cloudwatch_log_group

  # EKS Managed Node Groups
  eks_managed_node_group_defaults = {
    instance_types       = var.node_group_instance_types
    launch_template_name = ""
    disk_size            = 50
    tags = merge({
      "Name" : "${local.name_prefix}-ec2-${var.usage}-node"
      "Role" : var.usage
    }, local.common_tags)
  }
  eks_managed_node_groups  = local.eks_managed_node_groups
  node_security_group_tags = local.karpenter_tag

  tags = merge({
    "Name" : "${local.name_prefix}-eks-${var.usage}"
    "Role" : var.usage
  }, local.common_tags)
}
