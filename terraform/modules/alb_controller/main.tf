# IAM Role para ALB Controller
resource "aws_iam_role" "alb_controller" {
  name_prefix = "${var.cluster_name}-alb-controller-"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Federated = "arn:aws:iam::${data.aws_caller_identity.current.account_id}:oidc-provider/${var.oidc_provider_url}"
        }
        Action = "sts:AssumeRoleWithWebIdentity"
        Condition = {
          StringEquals = {
            "${var.oidc_provider_url}:sub" = "system:serviceaccount:kube-system:aws-load-balancer-controller"
            "${var.oidc_provider_url}:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })
}

# Policy para ALB Controller
resource "aws_iam_role_policy" "alb_controller" {
  name_prefix = "alb-controller-"
  role        = aws_iam_role.alb_controller.id

  policy = file("${path.module}/alb-controller-policy.json")
}

# Kubernetes ServiceAccount com anotação IRSA
resource "kubernetes_service_account" "alb_controller" {
  metadata {
    name      = "aws-load-balancer-controller"
    namespace = "kube-system"

    annotations = {
      "eks.amazonaws.com/role-arn" = aws_iam_role.alb_controller.arn
    }
  }

  depends_on = [var.cluster_id]
}

# Helm Chart para ALB Controller
resource "helm_release" "alb_controller" {
  name       = "aws-load-balancer-controller"
  repository = "https://aws.github.io/eks-charts"
  chart      = "aws-load-balancer-controller"
  namespace  = "kube-system"
  version    = var.alb_controller_version

  values = [
    yamlencode({
      serviceAccount = {
        create = false
        name   = kubernetes_service_account.alb_controller.metadata[0].name
      }
      clusterName = var.cluster_name
      aws = {
        region = var.aws_region
      }
    })
  ]

  depends_on = [kubernetes_service_account.alb_controller]
}

data "aws_caller_identity" "current" {}