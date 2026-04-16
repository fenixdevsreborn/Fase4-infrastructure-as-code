variable "repository_names" {
  description = "List of ECR repository names"
  type        = list(string)
  default     = ["users-api", "games-api", "payments-api", "notification-api"]
}