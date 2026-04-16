aws_region                  = "us-east-1"
environment                 = "prod"
project_name                = "fcg"
vpc_cidr                    = "10.0.0.0/16"
eks_cluster_name            = "fcg-prod-cluster"
eks_node_count              = 3
eks_node_type               = "t3.medium"
dynamodb_billing_mode       = "PAY_PER_REQUEST"
redis_node_type             = "cache.t3.micro"
opensearch_node_type        = "t3.small.search"
opensearch_node_count       = 2
enable_opensearch           = true

tags = {
  Owner       = "FIAP"
  Environment = "prod"
  CostCenter  = "FIAP-CloudGames"
}