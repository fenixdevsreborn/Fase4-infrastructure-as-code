terraform {
  backend "s3" {
    bucket         = "fcg-terraform-state-ACCOUNT_ID"
    key            = "prod/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "fcg-terraform-locks"
    encrypt        = true
  }
}