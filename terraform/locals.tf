locals {
  cluster_name = "${var.project_name}-${var.environment}"
  common_labels = {
    Environment = var.environment
    ManagedBy   = "Terraform"
    Project     = var.project_name
  }

  # Subnets por AZ
  availability_zones = data.aws_availability_zones.available.names
}

data "aws_availability_zones" "available" {
  state = "available"
}