resource "kubectl_manifest" "namespace_karpenter" {
  yaml_body  = <<YAML
apiVersion: v1
kind: Namespace
metadata:
  name: karpenter
YAML
  depends_on = [module.eks]
}

# Karpenter Controller IAM Role (IRSA)
module "iam_assumable_role_karpenter" {
  source                        = "terraform-aws-modules/iam/aws//modules/iam-assumable-role-with-oidc"
  version                       = "4.7.0"
  create_role                   = true
  role_name                     = "KarpenterControllerRole-${module.eks.cluster_name}"
  provider_url                  = module.eks.cluster_oidc_issuer_url
  oidc_fully_qualified_subjects = ["system:serviceaccount:karpenter:karpenter"]
}

resource "aws_iam_role_policy" "karpenter_contoller" {
  name = "KarpenterControllerPolicy-${module.eks.cluster_name}"
  role = module.iam_assumable_role_karpenter.iam_role_name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Action = [
          "ssm:GetParameter",
          "ec2:DescribeImages",
          "ec2:RunInstances",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeLaunchTemplates",
          "ec2:DescribeInstances",
          "ec2:DescribeInstanceTypes",
          "ec2:DescribeInstanceTypeOfferings",
          "ec2:DescribeAvailabilityZones",
          "ec2:DeleteLaunchTemplate",
          "ec2:CreateTags",
          "ec2:CreateLaunchTemplate",
          "ec2:CreateFleet",
          "ec2:DescribeSpotPriceHistory",
          "pricing:GetProducts"
        ]
        Effect   = "Allow"
        Resource = "*"
      },
      {
        "Action" : "ec2:TerminateInstances",
        "Condition" : {
          "StringLike" : {
            "ec2:ResourceTag/karpenter.sh/provisioner-name" : "*"
          }
        },
        "Effect" : "Allow",
        "Resource" : "*",
        "Sid" : "ConditionalEC2Termination"
      },
      {
        "Effect" : "Allow",
        "Action" : "iam:PassRole",
        "Resource" : module.eks.eks_managed_node_groups["${var.cluster_name}-node-group"].iam_role_arn,
        "Sid" : "PassNodeIAMRole"
      },
      {
        "Effect" : "Allow",
        "Action" : "eks:DescribeCluster",
        "Resource" : module.eks.cluster_arn,
        "Sid" : "EKSClusterEndpointLookup"
      }
    ]
  })
}

# Karpenter Node IAM Role
data "aws_iam_policy" "ssm_managed_instance" {
  arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_role_policy_attachment" "karpenter_ssm_policy" {
  role       = module.eks.eks_managed_node_groups["${var.cluster_name}-node-group"].iam_role_name
  policy_arn = data.aws_iam_policy.ssm_managed_instance.arn
}

resource "aws_iam_instance_profile" "karpenter" {
  name = "KarpenterNodeInstanceProfile-${module.eks.cluster_name}"
  role = module.eks.eks_managed_node_groups["${var.cluster_name}-node-group"].iam_role_name
}

# Karpenter CRD Helm Release
resource "helm_release" "karpenter_crd" {
  namespace  = "karpenter"
  name       = "karpenter-crd"
  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter-crd"
  version    = "v0.29.0"

  depends_on = [resource.kubectl_manifest.namespace_karpenter]
}

# Karpenter Helm Release
resource "helm_release" "karpenter" {
  namespace  = "karpenter"
  name       = "karpenter"
  repository = "oci://public.ecr.aws/karpenter"
  chart      = "karpenter"
  version    = "v0.29.0"

  depends_on = [helm_release.karpenter_crd]

  set {
    name  = "serviceAccount.annotations.eks\\.amazonaws\\.com/role-arn"
    value = module.iam_assumable_role_karpenter.iam_role_arn
  }

  set {
    name  = "settings.aws.clusterName"
    value = module.eks.cluster_name
  }

  set {
    name  = "settings.aws.clusterEndpoint"
    value = module.eks.cluster_endpoint
  }

  set {
    name  = "settings.aws.defaultInstanceProfile"
    value = aws_iam_instance_profile.karpenter.name
  }
}

# Override the default Karpenter Provisioner YAML
resource "kubectl_manifest" "provisioner" {
  depends_on = [helm_release.karpenter_crd, helm_release.karpenter]
  yaml_body  = <<YAML
apiVersion: karpenter.sh/v1alpha5
kind: Provisioner
metadata:
  name: karpenter-provisioner
  namespace: karpenter
spec:
  requirements:
    - key: node.kubernetes.io/instance-type
      operator: In
      values: ${jsonencode(var.karpenter_instance_types)}
    - key: topology.kubernetes.io/zone
      operator: In
      values: ${jsonencode(var.karpenter_instance_zones)}
    - key: karpenter.sh/capacity-type
      operator: In
      values: ${jsonencode(var.karpenter_instance_capacity_types)}
    - key: kubernetes.io/os
      operator: In
      values:
        - linux
    - key: kubernetes.io/arch
      operator: In
      values:
        - amd64
  consolidation:
    enabled: true
  taints:
    ${jsonencode(var.karpenter_taints)}
  providerRef:
    name: karpenter-node-template
  ttlSecondsUntilExpired: 2592000
YAML
}


# Override the default Karpenter Node Template YAML
resource "kubectl_manifest" "node_template" {
  depends_on = [helm_release.karpenter_crd, helm_release.karpenter]
  yaml_body = <<YAML
apiVersion: karpenter.k8s.aws/v1alpha1
kind: AWSNodeTemplate
metadata:
  name: karpenter-node-template
  namespace: karpenter
spec:
  # subnet, securityGroup tag
  subnetSelector:
    ${jsonencode(local.karpenter_tag)}
  securityGroupSelector:
    ${jsonencode(local.karpenter_tag)}
  instanceProfile: ${aws_iam_instance_profile.karpenter.name}
  amiSelector:
    aws-ids: ami-0f02f1ceaea9be0ae
  blockDeviceMappings:
    - deviceName: /dev/xvda
      ebs:
        volumeSize: 200Gi
        volumeType: gp3
        iops: 3000
        throughput: 125
        deleteOnTermination: true
  tags: ${jsonencode(merge(
  {
    "Name" : "${local.name_prefix}-ec2-${var.usage}-node",
    "Role" : var.usage
  },
  local.common_tags
))}
YAML
}
