variable "cluster_name" {
  type = string
}

variable "opensearch_version" {
  type    = string
  default = "2.7"
}

variable "node_type" {
  type    = string
  default = "t3.small.search"
}

variable "node_count" {
  type    = number
  default = 2
}

variable "ebs_volume_size" {
  type    = number
  default = 20
}