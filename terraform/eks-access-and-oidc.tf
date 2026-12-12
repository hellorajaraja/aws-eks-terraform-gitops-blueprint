terraform {
  required_version = ">= 1.6.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

variable "cluster_name" {
  type        = string
  description = "Target Amazon EKS cluster name"
  default     = "example-eks-cluster"
}

variable "platform_role_arn" {
  type        = string
  description = "IAM role ARN granted cluster access via EKS Access Entries"
  default     = "arn:aws:iam::111122223333:role/example-platform-admin"
}

variable "github_org_repo" {
  type        = string
  description = "GitHub org/repo allowed to assume the deployment role via OIDC"
  default     = "example-org/example-app"
}

# Example EKS Access Entry (modern replacement for managing aws-auth ConfigMaps manually)
resource "aws_eks_access_entry" "platform_admin" {
  cluster_name  = var.cluster_name
  principal_arn = var.platform_role_arn
  type          = "STANDARD"
}

resource "aws_eks_access_policy_association" "platform_admin_cluster_admin" {
  cluster_name  = var.cluster_name
  principal_arn = aws_eks_access_entry.platform_admin.principal_arn
  policy_arn    = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"

  access_scope {
    type = "cluster"
  }
}

# Example GitHub Actions OIDC IAM Role (avoids long-lived static AWS access keys)
data "aws_caller_identity" "current" {}

resource "aws_iam_role" "github_oidc_deployer" {
  name = "${var.cluster_name}-github-oidc-deployer"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/token.actions.githubusercontent.com"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "token.actions.githubusercontent.com:aud" = "sts.amazonaws.com"
          }
          StringLike = {
            "token.actions.githubusercontent.com:sub" = "repo:${var.github_org_repo}:ref:refs/heads/main"
          }
        }
      }
    ]
  })
}
