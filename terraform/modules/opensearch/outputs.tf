output "opensearch_endpoint" {
  value = aws_opensearch_domain.main.endpoint
}

output "opensearch_domain_name" {
  value = aws_opensearch_domain.main.domain_name
}

output "opensearch_domain_id" {
  value = aws_opensearch_domain.main.domain_id
}