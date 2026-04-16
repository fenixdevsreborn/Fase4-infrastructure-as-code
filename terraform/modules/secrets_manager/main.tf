# Secret para credenciais e endpoints das APIs
resource "aws_secretsmanager_secret" "api_secrets" {
  name_prefix             = "${var.cluster_name}-api-secrets-"
  description             = "API secrets for ${var.cluster_name}"
  recovery_window_in_days = 7

  tags = {
    Name = "${var.cluster_name}-api-secrets"
  }
}

resource "aws_secretsmanager_secret_version" "api_secrets" {
  secret_id = aws_secretsmanager_secret.api_secrets.id
  secret_string = jsonencode({
    redis_connection      = var.redis_connection
    opensearch_endpoint   = var.opensearch_endpoint
    opensearch_username   = var.opensearch_username
    opensearch_password   = var.opensearch_password
    dynamodb_table_games  = var.dynamodb_table_games
    dynamodb_table_reviews = var.dynamodb_table_reviews
    aws_region            = var.aws_region
  })
}