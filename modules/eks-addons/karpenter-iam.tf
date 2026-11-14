
# ============================================================
# KARPENTER CONTROLLER TRUST POLICY - EKS POD IDENTITY
# ============================================================

data "aws_iam_policy_document" "karpenter_controller_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["pods.eks.amazonaws.com"]
    }

    actions = [
      "sts:AssumeRole",
      "sts:TagSession"
    ]
  }
}

# ============================================================
# KARPENTER NODE TRUST POLICY
# ============================================================

data "aws_iam_policy_document" "karpenter_node_assume_role" {
  statement {
    effect = "Allow"

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }

    actions = [
      "sts:AssumeRole"
    ]
  }
}

# ============================================================
# KARPENTER NODE IAM ROLE
# ============================================================

resource "aws_iam_role" "karpenter_node" {
  name = "${var.cluster_name}-karpenter-node"

  assume_role_policy = (
    data.aws_iam_policy_document.karpenter_node_assume_role.json
  )

  tags = merge(var.common_tags, {
    Name      = "${var.cluster_name}-karpenter-node"
    Component = "karpenter"
    ManagedBy = "Terraform"
  })
}

# ============================================================
# NODE ROLE POLICIES
# ============================================================

resource "aws_iam_role_policy_attachment" "karpenter_node_cni" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKS_CNI_Policy"
}

resource "aws_iam_role_policy_attachment" "karpenter_node_worker" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEKSWorkerNodePolicy"
}

resource "aws_iam_role_policy_attachment" "karpenter_node_ecr" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryPullOnly"
}

resource "aws_iam_role_policy_attachment" "karpenter_node_ssm" {
  role       = aws_iam_role.karpenter_node.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# ============================================================
# KARPENTER CONTROLLER IAM ROLE
# ============================================================

resource "aws_iam_role" "karpenter_controller" {
  name = "${var.cluster_name}-karpenter-controller"

  assume_role_policy = (
    data.aws_iam_policy_document.karpenter_controller_assume_role.json
  )

  tags = merge(var.common_tags, {
    Name      = "${var.cluster_name}-karpenter-controller"
    Component = "karpenter"
    ManagedBy = "Terraform"
  })
}

# ============================================================
# BASE CONTROLLER POLICY
# ============================================================

resource "aws_iam_policy" "karpenter_controller" {
  name        = "${var.cluster_name}-karpenter-controller"
  description = "Karpenter controller EC2 and SSM permissions"

  policy = file(
    "${path.module}/policies/karpenter-controller.json"
  )

  tags = merge(var.common_tags, {
    Name      = "${var.cluster_name}-karpenter-controller-policy"
    Component = "karpenter"
    ManagedBy = "Terraform"
  })
}

resource "aws_iam_role_policy_attachment" "karpenter_controller" {
  role       = aws_iam_role.karpenter_controller.name
  policy_arn = aws_iam_policy.karpenter_controller.arn
}

# ============================================================
# EXTRA CONTROLLER POLICY
# ============================================================

resource "aws_iam_policy" "karpenter_controller_extra" {
  name        = "${var.cluster_name}-karpenter-controller-extra"
  description = "Karpenter EKS, IAM, SQS and pricing permissions"

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [
      {
        Sid      = "AllowEKSClusterDiscovery"
        Effect   = "Allow"
        Action   = ["eks:DescribeCluster"]
        Resource = "*"
      },

      {
        Sid    = "AllowEC2Discovery"
        Effect = "Allow"

        Action = [
          "ec2:DescribeInstanceTypeOfferings",
          "ec2:DescribeAvailabilityZones",
          "ec2:DescribeSpotPriceHistory",
          "ec2:DescribeInstanceTypes",
          "ec2:DescribeInstances",
          "ec2:DescribeSubnets",
          "ec2:DescribeSecurityGroups",
          "ec2:DescribeImages",
          "ec2:DescribeTags",
          "ec2:DescribeVpcs",
          "ec2:DescribeVolumes",
          "ec2:DescribeCapacityReservations"
        ]

        Resource = "*"
      },

      {
        Sid    = "AllowInstanceProfileManagement"
        Effect = "Allow"

        Action = [
          "iam:CreateInstanceProfile",
          "iam:DeleteInstanceProfile",
          "iam:GetInstanceProfile",
          "iam:ListInstanceProfiles",
          "iam:AddRoleToInstanceProfile",
          "iam:RemoveRoleFromInstanceProfile",
          "iam:TagInstanceProfile"
        ]

        Resource = "*"
      },

      {
        Sid      = "AllowPassKarpenterNodeRole"
        Effect   = "Allow"
        Action   = ["iam:PassRole"]
        Resource = aws_iam_role.karpenter_node.arn

        Condition = {
          StringEquals = {
            "iam:PassedToService" = "ec2.amazonaws.com"
          }
        }
      },

      {
        Sid    = "AllowInterruptionQueueAccess"
        Effect = "Allow"

        Action = [
          "sqs:GetQueueUrl",
          "sqs:GetQueueAttributes",
          "sqs:ReceiveMessage",
          "sqs:DeleteMessage"
        ]

        Resource = aws_sqs_queue.karpenter_interruption.arn
      },

      {
        Sid      = "AllowPricingDiscovery"
        Effect   = "Allow"
        Action   = ["pricing:GetProducts"]
        Resource = "*"
      }
    ]
  })

  tags = merge(var.common_tags, {
    Name      = "${var.cluster_name}-karpenter-controller-extra"
    Component = "karpenter"
    ManagedBy = "Terraform"
  })
}

resource "aws_iam_role_policy_attachment" "karpenter_controller_extra" {
  role       = aws_iam_role.karpenter_controller.name
  policy_arn = aws_iam_policy.karpenter_controller_extra.arn
}
