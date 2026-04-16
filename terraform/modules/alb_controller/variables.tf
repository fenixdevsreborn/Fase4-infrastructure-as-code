variable "cluster_name" {
  type = string
}

variable "cluster_id" {
  type = string
}

variable "oidc_provider_url" {
  type = string
}

variable "aws_region" {
  type = string
}

variable "alb_controller_version" {
  type    = string
  default = "2.6.2"
}