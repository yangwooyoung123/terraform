provider "aws" {
  region = "us-east-2"
}

resource "aws_s3_bucket" "myS3" {
  bucket = "ywy-bucket-0527"
  force_destroy = true

  tags = {
    Name        = "myS3"
    Environment = "Dev"
  }
}

resource "aws_s3_bucket_versioning" "myS3version" {
  bucket = aws_s3_bucket.myS3.id
  versioning_configuration {
    status = "Enabled"
  }
}

# terraform {
#   backend "s3" {
#     bucket = "ywy-bucket-0527"
#     key    = "global/s3/terraform.tfstate"
#     region = "us-east-2"
#     use_lockfile = true
#   }
# }

