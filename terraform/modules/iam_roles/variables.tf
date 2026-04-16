variable "cluster_name" {
  type = string
}

variable "oidc_provider_url" {
  type = string
}

variable "service_accounts" {
  type    = list(string)
  default = ["users-api", "games-api", "payments-api", "notification-api"]
}

variable "dynamodb_arns" {
  type = list(string)
}

variable "opensearch_domain_arn" {
  type = string
}

variable "secrets_manager_arn" {
  type = string
}

variable "aws_region" {
  type = string
}