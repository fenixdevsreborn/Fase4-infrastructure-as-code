output "games_table_name" {
  value = aws_dynamodb_table.games.name
}

output "games_table_arn" {
  value = aws_dynamodb_table.games.arn
}

output "reviews_table_name" {
  value = aws_dynamodb_table.reviews.name
}

output "reviews_table_arn" {
  value = aws_dynamodb_table.reviews.arn
}