output "eks_cluster_name" {
  description = "EKS Cluster name"
  value       = module.eks.cluster_name
}

output "eks_cluster_endpoint" {
  description = "EKS Cluster endpoint"
  value       = module.eks.cluster_endpoint
}

output "ecr_repository_urls" {
  description = "ECR repository URLs"
  value       = module.ecr.repository_urls
}

output "redis_endpoint" {
  description = "Redis endpoint"
  value       = module.elasticache.redis_endpoint
  sensitive   = false
}

output "opensearch_endpoint" {
  description = "OpenSearch endpoint"
  value       = module.opensearch.opensearch_endpoint
}

output "dynamodb_games_table" {
  description = "DynamoDB Games table name"
  value       = module.dynamodb.games_table_name
}

output "dynamodb_reviews_table" {
  description = "DynamoDB Reviews table name"
  value       = module.dynamodb.reviews_table_name
}

output "secrets_manager_secret_name" {
  description = "Secrets Manager secret name"
  value       = module.secrets_manager.secret_name
}

output "iam_role_arns" {
  description = "IAM role ARNs for services"
  value       = module.iam_roles.api_role_arns
}

output "configure_kubectl" {
  description = "Command to configure kubectl"
  value       = "aws eks update-kubeconfig --name ${module.eks.cluster_name} --region ${var.aws_region}"
}