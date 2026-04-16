variable "cluster_name" {
  type = string
}

variable "redis_connection" {
  type      = string
  sensitive = true
}

variable "opensearch_endpoint" {
  type = string
}

variable "opensearch_username" {
  type    = string
  default = "admin"
}

variable "opensearch_password" {
  type      = string
  sensitive = true
}

variable "dynamodb_table_games" {
  type = string
}

variable "dynamodb_table_reviews" {
  type = string
}

variable "aws_region" {
  type = string
}