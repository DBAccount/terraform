output "my_dynamo_db" {
  value = aws_dynamodb_table.image_metadata                                         # The actual value to be outputted
  description = "dynamo db output" # Description of what this output represents
}