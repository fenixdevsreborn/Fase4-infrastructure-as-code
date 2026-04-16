variable "cluster_name" {
  type = string
}

variable "subnet_ids" {
  type = list(string)
}

variable "security_group_id" {
  type = string
}

variable "node_type" {
  type    = string
  default = "cache.t3.micro"
}

variable "num_cache_nodes" {
  type    = number
  default = 1
}

variable "redis_version" {
  type    = string
  default = "7.0"
}

variable "automatic_failover_enabled" {
  type    = bool
  default = false
}