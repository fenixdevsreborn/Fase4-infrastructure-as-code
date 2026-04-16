variable "games_table_name" {
  description = "Games DynamoDB table name"
  type        = string
  default     = "Games"
}

variable "reviews_table_name" {
  description = "Reviews DynamoDB table name"
  type        = string
  default     = "GameReviews"
}

variable "billing_mode" {
  description = "Billing mode (PAY_PER_REQUEST or PROVISIONED)"
  type        = string
  default     = "PAY_PER_REQUEST"
}

variable "read_capacity_units" {
  description = "Read capacity units for PROVISIONED mode"
  type        = number
  default     = 5
}

variable "write_capacity_units" {
  description = "Write capacity units for PROVISIONED mode"
  type        = number
  default     = 5
}