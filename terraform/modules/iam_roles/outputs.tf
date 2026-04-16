output "api_role_arns" {
  value = {
    for service, role in aws_iam_role.api_role : service => role.arn
  }
}