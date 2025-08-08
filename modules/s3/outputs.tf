output "s3_bucket_name" {
  value = aws_s3_bucket.uploads                                         # The actual value to be outputted
  description = "output of the s3 resource creation"
}