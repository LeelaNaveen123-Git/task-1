
# ============================================================
# GLOBAL VARIABLES
# ============================================================

variable "aws_region" {
  description = "AWS region"
  type        = string
}

variable "project_name" {
  description = "Project name"
  type        = string
}

variable "environment" {
  description = "Environment name"
  type        = string
}

# ============================================================
# COMMON TAGS
# ============================================================

variable "common_tags" {
  description = "Common resource tags"
  type        = map(string)
  default     = {}
}

# ============================================================
# VPC
# ============================================================

variable "vpcs" {
  description = "VPC configuration"

  type = map(object({
    cidr_block           = string
    azs                  = list(string)
    public_subnets       = map(string)
    private_subnets      = map(string)
    enable_nat_gateway   = optional(bool, true)
    single_nat_gateway   = optional(bool, true)
    enable_dns_support   = optional(bool, true)
    enable_dns_hostnames = optional(bool, true)
  }))

  default = {}
}

# ============================================================
# SECURITY GROUPS
# ============================================================

variable "security_groups" {
  description = "Security group configuration"

  type = map(object({
    description = string
    vpc_name    = string

    ingress_rules = optional(map(object({
      description = optional(string)
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = optional(list(string), [])
    })), {})

    egress_rules = optional(map(object({
      description = optional(string)
      from_port   = number
      to_port     = number
      protocol    = string
      cidr_blocks = optional(list(string), [])
    })), {})
  }))

  default = {}
}

# ============================================================
# S3
# ============================================================

variable "s3_buckets" {
  description = "S3 bucket configuration"

  type = map(object({
    bucket_name                        = string
    enable_versioning                  = optional(bool, true)
    kms_key_arn                        = optional(string, null)
    noncurrent_version_expiration_days = optional(number, 90)
  }))

  default = {}
}

# ============================================================
# IAM
# ============================================================

variable "iam_roles" {
  description = "IAM role configuration"

  type = map(object({
    description      = optional(string, null)
    trusted_services = list(string)

    managed_policy_arns = optional(
      list(string),
      []
    )
  }))

  default = {}
}

# ============================================================
# EC2
# ============================================================

variable "ec2_instances" {
  description = "EC2 instance configuration"

  type = map(object({
    ami_id              = string
    instance_type       = string
    vpc_name            = string
    subnet_type         = string
    availability_zone   = string
    security_groups     = list(string)
    associate_public_ip = bool
    key_name            = optional(string, null)
    iam_role_name       = optional(string, null)
    root_volume_size    = number
    root_volume_type    = string
    monitoring          = bool
  }))

  default = {}
}

# ============================================================
# EKS
# ============================================================

variable "eks_clusters" {
  description = "EKS cluster configuration"

  type = map(object({

    # --------------------------------------------------------
    # CLUSTER CONFIGURATION
    # --------------------------------------------------------

    kubernetes_version = string
    vpc_name           = string

    endpoint_public_access  = bool
    endpoint_private_access = bool
    public_access_cidrs     = list(string)

    # --------------------------------------------------------
    # CLUSTER IAM ROLE
    # --------------------------------------------------------

    # Null means the EKS module creates the cluster IAM role.
    # Supply an ARN only when using an existing IAM role.

    cluster_iam_role_arn = optional(string, null)

    cluster_iam_role_additional_policies = optional(
      map(string),
      {}
    )

    attach_encryption_policy = optional(bool, true)
    # --------------------------------------------------------
    # KMS ENCRYPTION
    # --------------------------------------------------------

    kms_key_arn = optional(string, null)

    # --------------------------------------------------------
    # EKS MANAGED ADD-ONS
    # --------------------------------------------------------

    cluster_addons = optional(map(object({
      most_recent = optional(bool, true)
      before_compute = optional(bool, false)
    })), {})

    # --------------------------------------------------------
    # EKS MANAGED NODE GROUPS
    # --------------------------------------------------------

    node_groups = map(object({

      ami_id = optional(string, null)

      instance_types = list(string)

      min_size     = number
      max_size     = number
      desired_size = number

      capacity_type = string

      disk_size = number

      # Null means the EKS module creates the node IAM role.
      # Supply an ARN only when using an existing IAM role.

      iam_role_arn = optional(string, null)

      iam_role_additional_policies = optional(
        map(string),
        {}
      )

      launch_template_name = string
    }))

    # --------------------------------------------------------
    # EKS ACCESS ENTRIES
    # --------------------------------------------------------

    access_entries = optional(any, {})
  }))

  default = {}
}

# ============================================================
# EKS ADD-ONS
# ============================================================

variable "eks_addons_cluster_name" {
  description = "Existing EKS cluster name used by the add-ons module"
  type        = string
  default     = ""
}

variable "eks_addons_cluster_key" {
  description = "Key of the EKS cluster to which add-ons are deployed"
  type        = string
  default     = "main"
}

variable "deploy_eks_addons" {
  description = "Deploy Kubernetes add-ons after EKS cluster creation"
  type        = bool
  default     = false
}

# ============================================================
# KARPENTER
# ============================================================

variable "karpenter_version" {
  description = "Karpenter Helm chart version"
  type        = string
  default     = "1.14.1"
}

# ============================================================
# AWS LOAD BALANCER CONTROLLER
# ============================================================

variable "aws_load_balancer_controller_version" {
  description = "AWS Load Balancer Controller Helm chart version"
  type        = string
  default     = "3.4.1"
}
