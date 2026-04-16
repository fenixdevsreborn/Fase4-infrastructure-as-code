# VPC
module "vpc" {
  source = "./modules/vpc"

  vpc_cidr               = var.vpc_cidr
  cluster_name           = local.cluster_name
  availability_zones     = local.availability_zones
}

# EKS
module "eks" {
  source = "./modules/eks"

  cluster_name              = local.cluster_name
  public_subnet_ids         = module.vpc.public_subnet_ids
  private_subnet_ids        = module.vpc.private_subnet_ids
  eks_control_plane_sg_id   = module.vpc.eks_control_plane_sg_id
  eks_nodes_sg_id           = module.vpc.eks_nodes_sg_id
  desired_node_count        = var.eks_node_count
  node_type                 = var.eks_node_type
}

# ECR
module "ecr" {
  source = "./modules/ecr"

  repository_names = ["users-api", "games-api", "payments-api", "notification-api"]
}

# DynamoDB
module "dynamodb" {
  source = "./modules/dynamodb"

  games_table_name   = "Games"
  reviews_table_name = "GameReviews"
  billing_mode       = var.dynamodb_billing_mode
}

# ElastiCache Redis
module "elasticache" {
  source = "./modules/elasticache"

  cluster_name       = local.cluster_name
  subnet_ids         = module.vpc.private_subnet_ids
  security_group_id  = module.vpc.redis_sg_id
  node_type          = var.redis_node_type
  num_cache_nodes    = 1
  redis_version      = "7.0"
}

# OpenSearch
module "opensearch" {
  source = "./modules/opensearch"

  cluster_name           = local.cluster_name
  opensearch_version     = "2.7"
  node_type              = var.opensearch_node_type
  node_count             = var.opensearch_node_count
  ebs_volume_size        = 20
}

# Secrets Manager
module "secrets_manager" {
  source = "./modules/secrets_manager"

  cluster_name              = local.cluster_name
  redis_connection          = module.elasticache.redis_connection_string
  opensearch_endpoint       = module.opensearch.opensearch_endpoint
  opensearch_username       = "admin"
  opensearch_password       = random_password.opensearch.result
  dynamodb_table_games      = module.dynamodb.games_table_name
  dynamodb_table_reviews    = module.dynamodb.reviews_table_name
  aws_region                = var.aws_region
}

# IAM Roles (IRSA)
module "iam_roles" {
  source = "./modules/iam_roles"

  cluster_name              = local.cluster_name
  oidc_provider_url         = module.eks.oidc_provider_url
  dynamodb_arns             = [module.dynamodb.games_table_arn, module.dynamodb.reviews_table_arn]
  opensearch_domain_arn     = "arn:aws:es:${var.aws_region}:${data.aws_caller_identity.current.account_id}:domain/${local.cluster_name}-search"
  secrets_manager_arn       = module.secrets_manager.secret_arn
  aws_region                = var.aws_region
}

# ALB Controller
module "alb_controller" {
  source = "./modules/alb_controller"

  cluster_name       = local.cluster_name
  cluster_id         = module.eks.cluster_name
  oidc_provider_url  = module.eks.oidc_provider_url
  aws_region         = var.aws_region
}

# CloudWatch Log Group
resource "aws_cloudwatch_log_group" "eks_cluster" {
  name              = "/aws/eks/${local.cluster_name}/cluster"
  retention_in_days = 7

  tags = {
    Name = "${local.cluster_name}-logs"
  }
}

# Gerar senha para OpenSearch (usar em Secrets Manager)
resource "random_password" "opensearch" {
  length  = 16
  special = true
}

data "aws_caller_identity" "current" {}