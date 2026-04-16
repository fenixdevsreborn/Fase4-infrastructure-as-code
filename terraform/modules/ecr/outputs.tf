output "repository_urls" {
  value = {
    for name, repo in aws_ecr_repository.apis : name => repo.repository_url
  }
}

output "registry_id" {
  value = aws_ecr_repository.apis[keys(aws_ecr_repository.apis)[0]].registry_id
}