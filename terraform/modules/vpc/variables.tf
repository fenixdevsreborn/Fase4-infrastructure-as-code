variable "vpc_cidr" {
  description = "VPC CIDR block"
  type        = string
}

variable "cluster_name" {
  description = "EKS Cluster name"
  type        = string
}

variable "availability_zones" {
  description = "List of availability zones"
  type        = list(string)
}