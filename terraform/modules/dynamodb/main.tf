# DynamoDB Table - Games
resource "aws_dynamodb_table" "games" {
  name           = var.games_table_name
  billing_mode   = var.billing_mode
  hash_key       = "GameId"
  range_key      = "CreatedAt"

  attribute {
    name = "GameId"
    type = "S"
  }

  attribute {
    name = "CreatedAt"
    type = "S"
  }

  # Global Secondary Index para queries por Data
  global_secondary_index {
    name            = "CreatedAtIndex"
    hash_key        = "CreatedAt"
    projection_type = "ALL"

    dynamic "provisioned_throughput" {
      for_each = var.billing_mode == "PROVISIONED" ? [1] : []
      content {
        read_capacity_units  = var.read_capacity_units
        write_capacity_units = var.write_capacity_units
      }
    }
  }

  dynamic "provisioned_throughput" {
    for_each = var.billing_mode == "PROVISIONED" ? [1] : []
    content {
      read_capacity_units  = var.read_capacity_units
      write_capacity_units = var.write_capacity_units
    }
  }

  stream_specification {
    stream_view_type = "NEW_AND_OLD_IMAGES"
  }

  point_in_time_recovery {
    enabled = true
  }

  ttl {
    attribute_name = "ExpiresAt"
    enabled        = true
  }

  tags = {
    Name = var.games_table_name
  }
}

# DynamoDB Table - Reviews
resource "aws_dynamodb_table" "reviews" {
  name           = var.reviews_table_name
  billing_mode   = var.billing_mode
  hash_key       = "ReviewId"
  range_key      = "GameId"

  attribute {
    name = "ReviewId"
    type = "S"
  }

  attribute {
    name = "GameId"
    type = "S"
  }

  global_secondary_index {
    name            = "GameIdIndex"
    hash_key        = "GameId"
    projection_type = "ALL"

    dynamic "provisioned_throughput" {
      for_each = var.billing_mode == "PROVISIONED" ? [1] : []
      content {
        read_capacity_units  = var.read_capacity_units
        write_capacity_units = var.write_capacity_units
      }
    }
  }

  dynamic "provisioned_throughput" {
    for_each = var.billing_mode == "PROVISIONED" ? [1] : []
    content {
      read_capacity_units  = var.read_capacity_units
      write_capacity_units = var.write_capacity_units
    }
  }

  point_in_time_recovery {
    enabled = true
  }

  tags = {
    Name = var.reviews_table_name
  }
}