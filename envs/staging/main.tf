module "production_bucket"{
  source = "../../modules/s3"
  bucket_name = "my-prod-bucket"
}

module "stage_bucket"{
  source = "../../modules/s3"
  bucket_name = "my-stage-bucket"
}

module "production_dynamo_db" {
  source = "../../modules/database"
  table_name = "my-table"
}