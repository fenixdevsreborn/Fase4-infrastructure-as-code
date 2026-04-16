# OpenSearch Domain
resource "aws_opensearch_domain" "main" {
  domain_name            = "${var.cluster_name}-search"
  engine_version         = var.opensearch_version
  domain_endpoint_options {
    enforce_https       = true
    tls_security_policy = "Policy-Min-TLS-1-2-2019-07"
  }

  cluster_config {
    instance_type = var.node_type
    instance_count = var.node_count
  }

  ebs_options {
    ebs_enabled = true
    volume_size = var.ebs_volume_size
    volume_type = "gp3"
  }

  access_policies = data.aws_iam_policy_document.opensearch_access.json

  advanced_options = {
    "indices.fielddata.cache.size" = "25"
  }

  node_to_node_encryption_options {
    enabled = true
  }

  encryption_at_rest_options {
    enabled = true
  }

  auto_tune_options {
    desired_state = "ENABLED"
    maintenance_schedule {
      start_hour_of_window = 2
      day_of_week          = "SUN"
    }
  }

  depends_on = [aws_opensearch_domain_policy.main]

  tags = {
    Name = "${var.cluster_name}-opensearch"
  }
}

# OpenSearch Domain Policy
resource "aws_opensearch_domain_policy" "main" {
  domain_name = aws_opensearch_domain.main.domain_name

  access_policies = data.aws_iam_policy_document.opensearch_access.json
}

data "aws_iam_policy_document" "opensearch_access" {
  statement {
    principals {
      type        = "*"
      identifiers = ["*"]
    }

    actions = ["es:*"]

    resources = ["arn:aws:es:*:*:domain/${var.cluster_name}-search/*"]
  }
}