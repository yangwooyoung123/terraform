#
# [실습1] 입력 변수 및 출력 변수 설정하기
#

# provider 설정 - 특별하게 설정x default region에서 생성됨
provider "aws" {
  region = "us-east-2"
}

# # [실습1] 입력 변수 선언
# variable "security_group_name" {
#   description = "My SG name"
#   type        = string
#   default     = "allow_80"
# }

# 1. 보안 그룹 생성
resource "aws_security_group" "allow_80" {
  name        = var.security_group_name
  description = "Allow TLS inbound traffic and all outbound traffic"

  tags = {
    Name = "allow_${var.web_port}" #[실습2]
  }
}
# 인바운드 규칙
resource "aws_vpc_security_group_ingress_rule" "allow_80" {
  security_group_id = aws_security_group.allow_80.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = var.web_port #[실습2]
  to_port           = var.web_port #[실습2]
  ip_protocol       = "tcp"
}
# 아웃바운드 규칙
resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.allow_80.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 2. 인스턴스 생성
resource "aws_instance" "myinstance" {
  ami                    = "ami-03a112ae6a20795ec"
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.allow_80.id]

  user_data_replace_on_change = true
  user_data                   = <<-EOF
        #!/bin/bash
        apt update
        apt install -y apache2
        echo "My Ubuntu WEB" > /var/www/html/index.html
        systemctl start apache2
        EOF

  tags = {
    Name = "My-First-Instance"
  }
}
# # [실습1] 출력 변수 선언
# output "myinstance_public_ip" {
#   description = "My instance Public Ip"
#   value       = aws_instance.myinstance.public_ip
# }