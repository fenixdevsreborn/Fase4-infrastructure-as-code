# Bootstrap: S3 + DynamoDB para armazenar Terraform State remotamente
# Execute ANTES de qualquer outro terraform apply!
# aws-cli deve estar configurado com credenciais

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Environment = "bootstrap"
      ManagedBy   = "Terraform"
      Project     = "FIAP-CloudGames"
    }
  }
}

# S3 Bucket para armazenar state
resource "aws_s3_bucket" "terraform_state" {
  bucket = "fcg-terraform-state-${data.aws_caller_identity.current.account_id}"

  tags = {
    Name = "fcg-terraform-state"
  }
}

# Versionamento no S3
resource "aws_s3_bucket_versioning" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Criptografia S3
resource "aws_s3_bucket_server_side_encryption_configuration" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Bloquear acesso público ao bucket
resource "aws_s3_bucket_public_access_block" "terraform_state" {
  bucket = aws_s3_bucket.terraform_state.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# DynamoDB Table para State Locking
resource "aws_dynamodb_table" "terraform_locks" {
  name           = "fcg-terraform-locks"
  billing_mode   = "PAY_PER_REQUEST"
  hash_key       = "LockID"

  attribute {
    name = "LockID"
    type = "S"
  }

  tags = {
    Name = "fcg-terraform-locks"
  }
}

# Data source para obter Account ID
data "aws_caller_identity" "current" {}

# Outputs para usar na configuração do backend
output "s3_bucket_name" {
  description = "Nome do bucket S3 para Terraform State"
  value       = aws_s3_bucket.terraform_state.id
}

output "dynamodb_table_name" {
  description = "Nome da tabela DynamoDB para state locking"
  value       = aws_dynamodb_table.terraform_locks.name
}

output "aws_account_id" {
  description = "AWS Account ID"
  value       = data.aws_caller_identity.current.account_id
}

output "region" {
  description = "AWS Region"
  value       = var.aws_region
}