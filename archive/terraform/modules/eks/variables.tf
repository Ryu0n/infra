variable "env" {
  description = "prd, stg, dev, all, arc"
  type        = string
  default     = "dev"
}

variable "region" {
  description = "Short Region like apn2 (ap-northeast-2)"
  type        = string
  default     = "apn2"
}

variable "service_name" {
  description = "The project or product name"
  type        = string
  default     = "peer-test"
}

variable "service_owner" {
  description = "Service Management team or part"
  type        = string
  default     = "DEV"
}

variable "usage" {
  description = "The usage of the EKS cluster"
  type        = string
  default     = "main"
}

locals {
  name_prefix = "${var.env}-${var.region}-${var.service_name}"

  common_tags = {
    "Env"       = var.env
    "Service"   = var.service_name
    "Owner"     = var.service_owner
    "Role"      = var.usage
    "Terraform" = "true"
  }
}

variable "cluster_name" {
  description = "The name of the EKS cluster"
  type        = string
}

variable "cluster_version" {
  description = "The Kubernetes version for the EKS cluster"
  type        = string
  default     = "1.30"
}

variable "vpc_id" {
  description = "The VPC ID for the EKS cluster"
  type        = string
}

variable "subnet_ids" {
  description = "The subnet IDs for the EKS cluster"
  type        = list(string)
}

variable "create_cloudwatch_log_group" {
  description = "Whether to create a CloudWatch log group for the EKS cluster"
  type        = bool
  default     = false
}

variable "node_group_instance_types" {
  description = "The instance types for the EKS managed node group"
  type        = list(string)
  default     = ["t3a.large"]
}

variable "node_group_ami_type" {
  description = "The AMI type for the EKS managed node group"
  type        = string
  default     = "AL2_x86_64"
}

variable "node_group_instance_capacity_type" {
  description = "The capacity type for the EKS managed node group"
  type        = string
  default     = "ON_DEMAND"
}

variable "node_group_instance_min_size" {
  description = "The minimum size for the EKS managed node group"
  type        = number
}

variable "node_group_instance_max_size" {
  description = "The maximum size for the EKS managed node group"
  type        = number
}

variable "node_group_instance_desired_size" {
  description = "The desired size for the EKS managed node group"
  type        = number
}

variable "node_group_instance_volume_size" {
  description = "The volume size for the EKS managed node group"
  type        = number
  default     = 50
}

variable "node_group_instance_volume_type" {
  description = "The volume type for the EKS managed node group"
  type        = string
  default     = "gp3"
}

variable "karpenter_instance_types" {
  description = "The instance types for the Karpenter provisioner"
  type        = list(string)
  default     = ["t3a.large"]
}

variable "karpenter_instance_zones" {
  description = "The zones for the Karpenter provisioner"
  type        = list(string)
  default     = ["ap-northeast-2a", "ap-northeast-2b", "ap-northeast-2c", "ap-northeast-2d"]
}

variable "karpenter_instance_capacity_types" {
  description = "The capacity types for the Karpenter provisioner"
  type        = list(string)
  default     = ["on-demand"]
}

variable "karpenter_taints" {
  description = "The taints for the node provisioned by Karpenter provisioner"
  type        = list(map(string))
  default     = []
}

variable "enable_nginx_ingress_controller" {
  description = "Whether to enable the NGINX Ingress Controller"
  type        = bool
  default     = false
}

variable "ingress_controller_load_balancer_type" {
  description = "The type of load balancer for the NGINX Ingress Controller"
  type        = string
  default     = "nlb"
}

variable "ingress_controller_load_balancer_ssl_cert_arn" {
  description = "The ARN of the SSL certificate for the NGINX Ingress Controller"
  type        = string
  default     = "value"
}

variable "manifest_provider_role_arn" {
  description = "The ARN of the IAM role for the helm or kubectl manifest provider"
  type        = string
}

locals {
  ebs_csi_service_account_namespace = "kube-system"
  ebs_csi_service_account_name      = "ebs-csi-controller-sa"
  efs_csi_service_account_namespace = "kube-system"
  efs_csi_service_account_name      = "efs-csi-controller-sa"
  ebs_specifications = {
    xvda = {
      device_name = "/dev/xvda"
      ebs = {
        volume_size           = var.node_group_instance_volume_size
        volume_type           = var.node_group_instance_volume_type
        iops                  = 3000
        throughput            = 150
        encrypted             = true
        delete_on_termination = true
      }
    }
  }

  eks_managed_node_groups = {
    "${var.cluster_name}-node-group" = {
      min_size              = var.node_group_instance_min_size
      max_size              = var.node_group_instance_max_size
      desired_size          = var.node_group_instance_desired_size
      block_device_mappings = local.ebs_specifications
      instance_types        = var.node_group_instance_types
      ami_type              = var.node_group_ami_type
      capacity_type         = var.node_group_instance_capacity_type
    }
  }


  karpenter_tag = {
    "karpenter.sh/discovery/${var.cluster_name}" = "owned"
  }
}
