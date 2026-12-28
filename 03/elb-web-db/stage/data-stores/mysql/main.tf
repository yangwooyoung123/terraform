provider "aws" {
  region = "us-east-2"
}

# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_instance
resource "aws_db_instance" "myDBinstance" {
  identifier           = "mydbinstance"
  allocated_storage    = 10
  db_name              = var.db_name
  engine               = "mysql"
  engine_version       = "8.4"
  instance_class       = "db.t3.micro"
  username             = var.db_user
  password             = var.db_password
  parameter_group_name = "default.mysql8.4"
  allow_major_version_upgrade = true   # 메이저 업그레이드 허용
  apply_immediately           = true   # 유지 관리 시간까지 기다리지 않고 바로 적용
  skip_final_snapshot  = true
}

terraform {
  backend "s3" {
    bucket = "ywy-bucket-0527"
    key    = "stage/data-stores/mysql/terraform.tfstate"
    region = "us-east-2"
    use_lockfile = true
  }
}