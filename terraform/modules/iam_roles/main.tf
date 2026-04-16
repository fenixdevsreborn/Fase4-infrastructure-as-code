# IAM Role para APIs acessarem DynamoDB, OpenSearch, etc.
resource "aws_iam_role" "api_role" {
  for_each = toset(var.service_accounts)

  name_prefix = "${var.cluster_name}-${each.value}-"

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
            "${var.oidc_provider_url}:sub" = "system:serviceaccount:production:${each.value}-sa"
            "${var.oidc_provider_url}:aud" = "sts.amazonaws.com"
          }
        }
      }
    ]
  })

  tags = {
    Name = "${var.cluster_name}-${each.value}-role"
  }
}

# Policy para DynamoDB
resource "aws_iam_role_policy" "dynamodb_access" {
  for_each = aws_iam_role.api_role

  name_prefix = "dynamodb-"
  role        = each.value.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "dynamodb:GetItem",
          "dynamodb:PutItem",
          "dynamodb:UpdateItem",
          "dynamodb:DeleteItem",
          "dynamodb:Query",
          "dynamodb:Scan",
          "dynamodb:BatchGetItem",
          "dynamodb:BatchWriteItem"
        ]
        Resource = var.dynamodb_arns
      }
    ]
  })
}

# Policy para OpenSearch
resource "aws_iam_role_policy" "opensearch_access" {
  for_each = aws_iam_role.api_role

  name_prefix = "opensearch-"
  role        = each.value.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "es:ESHttpGet",
          "es:ESHttpHead",
          "es:ESHttpPost",
          "es:ESHttpPut",
          "es:ESHttpDelete"
        ]
        Resource = "${var.opensearch_domain_arn}/*"
      }
    ]
  })
}

# Policy para CloudWatch Logs
resource "aws_iam_role_policy" "cloudwatch_logs" {
  for_each = aws_iam_role.api_role

  name_prefix = "cloudwatch-logs-"
  role        = each.value.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "logs:CreateLogGroup",
          "logs:CreateLogStream",
          "logs:PutLogEvents",
          "logs:DescribeLogStreams"
        ]
        Resource = "arn:aws:logs:${var.aws_region}:${data.aws_caller_identity.current.account_id}:log-group:/aws/eks/${var.cluster_name}/*"
      }
    ]
  })
}

# Policy para Secrets Manager
resource "aws_iam_role_policy" "secrets_manager" {
  for_each = aws_iam_role.api_role

  name_prefix = "secrets-manager-"
  role        = each.value.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue",
          "secretsmanager:DescribeSecret"
        ]
        Resource = "${var.secrets_manager_arn}:secret:*"
      }
    ]
  })
}

data "aws_caller_identity" "current" {}