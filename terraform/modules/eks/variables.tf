variable "cluster_name" {
  type = string
}

variable "kubernetes_version" {
  type    = string
  default = "1.28"
}

variable "public_subnet_ids" {
  type = list(string)
}

variable "private_subnet_ids" {
  type = list(string)
}

variable "eks_control_plane_sg_id" {
  type = string
}

variable "eks_nodes_sg_id" {
  type = string
}

variable "desired_node_count" {
  type    = number
  default = 3
}

variable "min_node_count" {
  type    = number
  default = 3
}

variable "max_node_count" {
  type    = number
  default = 10
}

variable "node_type" {
  type    = string
  default = "t3.medium"
}

variable "vpc_cni_version" {
  type    = string
  default = null  # Latest
}

variable "coredns_version" {
  type    = string
  default = null  # Latest
}

variable "kube_proxy_version" {
  type    = string
  default = null  # Latest
}