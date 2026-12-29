/*
net 모듈 작업 순서
1) VPC 생성
2) Internet Gateway 생성 및 연결
3) Public Subnet 2개 생성 (for_each)
4) Public Routing Table 생성
5) 서브넷 - 라우팅 테이블 연결 2개 (for_each)
6) 보안 그룹 2개 생성 - ALB, ECS (for_each)
7) 인바운드 규칙 2개 생성
8) 아웃바운드 규칙 2개 생성 (for_each)
*/

# 1) VPC 생성
# Resource: aws_vpc
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc

resource "aws_vpc" "myVPC" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"

  tags = var.vpc_tag
}


# 2) Internet Gateway 생성 및 연결
# Resource: aws_internet_gateway
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway

resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id
  tags   = var.igw_tag
}


# 3) Public Subnet 2개 생성 (for_each)
# Resource: aws_subnet
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet

resource "aws_subnet" "myPubSN" {
  for_each = var.public_subnets
  vpc_id   = aws_vpc.myVPC.id

  cidr_block              = each.value.cidr
  availability_zone       = each.value.az
  map_public_ip_on_launch = true

  tags = { Name = each.key }
}

# 4) Public Routing Table 생성
# Resource: aws_route_table
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table

resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }
  tags = var.pubRT_tag
}


# 5) 서브넷 - 라우팅 테이블 연결 2개 (for_each)
# Resource: aws_route_table_association
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association

resource "aws_route_table_association" "myPubRTassoc" {
  for_each       = aws_subnet.myPubSN
  subnet_id      = each.value.id
  route_table_id = aws_route_table.myPubRT.id
}


# 6) 보안 그룹 2개 생성 - ALB, ECS (for_each)
# Resource: aws_security_group
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group
resource "aws_security_group" "mySG" {
  for_each    = var.security_group
  name        = each.key
  description = each.value
  vpc_id      = aws_vpc.myVPC.id

  tags = { Name = each.key }
}

# 7) 인바운드 규칙 2개 생성
# Resource: aws_vpc_security_group_ingress_rule
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_ingress_rule
# 7-1) ALB: 인터넷(0.0.0.0/0)에서 80 허용
resource "aws_vpc_security_group_ingress_rule" "allow_alb_in_HTTP" {
  security_group_id = aws_security_group.mySG["alb-sg"].id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = var.web_port
  ip_protocol       = "tcp"
  to_port           = var.web_port
}

# 7-2) ECS: ALB 보안 그룹에서만 80 허용
resource "aws_vpc_security_group_ingress_rule" "allow_ecs_in_HTTP" {
  security_group_id            = aws_security_group.mySG["ecs-sg"].id
  referenced_security_group_id = aws_security_group.mySG["alb-sg"].id
  from_port                    = var.web_port
  ip_protocol                  = "tcp"
  to_port                      = var.web_port
}

# 8) 아웃바운드 규칙 2개 생성 - 전체 허용 (for_each)
# Resource: aws_vpc_security_group_egress_rule
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc_security_group_egress_rule

resource "aws_vpc_security_group_egress_rule" "allow_all" {
  for_each          = aws_security_group.mySG
  security_group_id = each.value.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # 모든 트래픽 허용
}