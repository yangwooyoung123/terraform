provider "aws" {
  region = var.aws_region
}

# 상태 정보를 저장하기 전에 S3를 생성해야 한다. -> 여기에 대한 outputs가 필요함 -> backend 설정
# [참고] http://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/s3_bucket
resource "aws_s3_bucket" "myTFstate" {
  bucket = "ywy-bucket-0527"

  tags = {
    Name = "myTFstate"
  }
}

# [참고] https://developer.hashicorp.com/terraform/language/backend/s3
terraform {
  backend "s3" {
    bucket       = "ywy-bucket-0527"
    key          = "global/s3/terraform.tfstate"
    region       = "us-east-2"
    use_lockfile = true # 예전에는 DynamoDB로 저장을 하게 했는데 현재 S3에 저장할수도 있음!
  }
}





