
# ============================================================
# EKS CLUSTER
# ============================================================

variable "cluster_name" {
  description = "EKS cluster name"
  type        = string
}

variable "kubernetes_version" {
  description = "EKS Kubernetes version"
  type        = string
}

# ============================================================
# NETWORK
# ============================================================

variable "vpc_id" {
  description = "VPC ID"
  type        = string
}

variable "private_subnet_ids" {
  description = "Private subnet IDs"
  type        = map(string)
}

variable "control_plane_subnet_ids" {
  description = "Control plane subnet IDs"
  type        = map(string)
}

# ============================================================
# EKS API ENDPOINT
# ============================================================

variable "endpoint_public_access" {
  description = "Enable public EKS API endpoint"
  type        = bool
}

variable "endpoint_private_access" {
  description = "Enable private EKS API endpoint"
  type        = bool
}

variable "public_access_cidrs" {
  description = "Allowed public endpoint CIDRs"
  type        = list(string)
}

# ============================================================
# CLUSTER IAM
# ============================================================

variable "cluster_iam_role_arn" {
  description = "Existing cluster IAM role ARN; null creates a role"
  type        = string
  default     = null
  nullable    = true
}

variable "cluster_iam_role_additional_policies" {
  description = "Additional managed policies for cluster IAM role"
  type        = map(string)
  default     = {}
}

# ============================================================
# KMS
# ============================================================

variable "kms_key_arn" {
  description = "Existing customer-managed KMS key ARN"
  type        = string
  default     = null
  nullable    = true
}

variable "attach_encryption_policy" {
  description = "Attach EKS encryption permissions to cluster IAM role"
  type        = bool
  default     = true
}

# ============================================================
# EKS ADD-ONS
# ============================================================



variable "cluster_addons" {
  description = "Configuration for EKS managed add-ons"

  type = map(object({
    most_recent    = bool
    before_compute = optional(bool, false)
  }))

  default = {}
}



# ============================================================
# EKS NODE GROUPS
# ============================================================

variable "node_groups" {
  description = "EKS managed node groups"

  type = map(object({

    ami_id = optional(string, null)

    instance_types = list(string)

    min_size     = number
    max_size     = number
    desired_size = number

    capacity_type = string

    disk_size = number

    iam_role_arn = optional(string, null)

    iam_role_additional_policies = optional(
      map(string),
      {}
    )

    launch_template_name = string
  }))

  default = {}
}

# ============================================================
# EKS ACCESS ENTRIES
# ============================================================

variable "access_entries" {
  description = "EKS access entries"
  type        = any
  default     = {}
}

# ============================================================
# TAGS
# ============================================================

variable "tags" {
  description = "EKS resource tags"
  type        = map(string)
  default     = {}
}
