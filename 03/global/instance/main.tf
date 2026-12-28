# https://developer.hashicorp.com/terraform/language/settings/backends/s3
provider "aws" {
  region = "us-east-2"
}

# [참고] https://developer.hashicorp.com/terraform/language/backend/s3
terraform {
  backend "s3" {
    bucket       = "ywy-bucket-0527"
    key          = "global/instance/terraform.tfstate"
    region       = "us-east-2"
    use_lockfile = true
  }
}

resource "aws_instance" "myEC2" {
  ami           = "ami-0f96abf95aafa8434"
  instance_type = "t3.micro"

  tags = {
    Name = "myEC2"
  }
}
