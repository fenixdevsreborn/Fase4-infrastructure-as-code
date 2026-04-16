# ElastiCache Subnet Group
resource "aws_elasticache_subnet_group" "main" {
  name       = "${var.cluster_name}-redis-sg"
  subnet_ids = var.subnet_ids

  tags = {
    Name = "${var.cluster_name}-redis-subnet-group"
  }
}

# ElastiCache Redis Cluster
resource "aws_elasticache_cluster" "redis" {
  cluster_id           = "${var.cluster_name}-redis"
  engine               = "redis"
  node_type            = var.node_type
  num_cache_nodes      = var.num_cache_nodes
  parameter_group_name = aws_elasticache_parameter_group.default.name
  engine_version       = var.redis_version
  port                 = 6379

  subnet_group_name       = aws_elasticache_subnet_group.main.name
  security_group_ids      = [var.security_group_id]
  automatic_failover_enabled = var.automatic_failover_enabled

  at_rest_encryption_enabled = true
  transit_encryption_enabled = false  # Ativar em produção se necessário

  apply_immediately = false

  tags = {
    Name = "${var.cluster_name}-redis"
  }

  depends_on = [aws_elasticache_parameter_group.default]
}

# Parameter Group
resource "aws_elasticache_parameter_group" "default" {
  name   = "${var.cluster_name}-redis-params"
  family = "redis7"

  parameter {
    name  = "maxmemory-policy"
    value = "allkeys-lru"
  }

  tags = {
    Name = "${var.cluster_name}-redis-params"
  }
}