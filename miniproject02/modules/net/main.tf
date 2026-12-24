/*
1) VPC 생성
2) Internet gateway 생성 및 연결
3) Public Subnet 2개 생성
4) Private Subnet 2개 생성
5) NAT Gateway 생성 - Public Subnet 1번에 연결
6) Public Routing Table 생성
7) Private Routing Table 생성
8) 각 서브넷 - 라우팅 테이블 연결 (4개)
*/

# 1) VPC 생성
# Resource: aws_vpc
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc
resource "aws_vpc" "myVPC" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"
  tags             = var.vpc_tag
}

# 2) Internet gateway 생성 및 연결
# Resource: aws_internet_gateway
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id
  tags   = var.igw_tag
}

# 3) Public Subnet 2개 생성
# Resource: aws_subnet
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet
resource "aws_subnet" "myPubSN1" {
  vpc_id                  = aws_vpc.myVPC.id
  availability_zone       = var.availability_zone1
  cidr_block              = var.pubsn1_cidr
  map_public_ip_on_launch = true
  tags                    = var.pubsn1_tag
}

resource "aws_subnet" "myPubSN2" {
  vpc_id                  = aws_vpc.myVPC.id
  availability_zone       = var.availability_zone2
  cidr_block              = var.pubsn2_cidr
  map_public_ip_on_launch = true
  tags                    = var.pubsn2_tag
}

# 4) Private Subnet 2개 생성
# Resource: aws_subnet
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet
resource "aws_subnet" "myPriSN1" {
  vpc_id            = aws_vpc.myVPC.id
  availability_zone = var.availability_zone1
  cidr_block        = var.prisn1_cidr
  tags              = var.prisn1_tag
}

resource "aws_subnet" "myPriSN2" {
  vpc_id            = aws_vpc.myVPC.id
  availability_zone = var.availability_zone2
  cidr_block        = var.prisn2_cidr
  tags              = var.prisn2_tag
}

# 5) NAT Gateway 생성
# Resource: aws_eip, aws_nat_gateway
#   + EIP(탄력적 IP) 추가하고 NAT Gateway추가/EIP 할당
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip
resource "aws_eip" "myEIP" {
  domain = "vpc"
  tags   = var.eip_tag
}
#   + NAT Gateway 추가
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway
resource "aws_nat_gateway" "myNAT-GW" {
  allocation_id = aws_eip.myEIP.id
  subnet_id     = aws_subnet.myPubSN1.id
  tags          = var.natgw_tag

  depends_on = [aws_internet_gateway.myIGW]
}

#6) Public Routing Table 생성
# Resource: aws_route_table 
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table
resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = var.pubrt_cidr
    gateway_id = aws_internet_gateway.myIGW.id
  }

  tags = var.pubrt_tag
}

#7) Private Routing Table 생성
# Resource: aws_route_table 
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table
resource "aws_route_table" "myPriRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block     = var.prirt_cidr
    nat_gateway_id = aws_nat_gateway.myNAT-GW.id
  }

  tags = var.prirt_tag
}

# 8) 각 서브넷 - 라우팅 테이블 연결 (4개)
# Resource: aws_route_table_association
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association
resource "aws_route_table_association" "mypubsn1_RTassoc" {
  subnet_id      = aws_subnet.myPubSN1.id
  route_table_id = aws_route_table.myPubRT.id
}
resource "aws_route_table_association" "mypubsn2_RTassoc" {
  subnet_id      = aws_subnet.myPubSN2.id
  route_table_id = aws_route_table.myPubRT.id
}
resource "aws_route_table_association" "myprisn1_RTassoc" {
  subnet_id      = aws_subnet.myPriSN1.id
  route_table_id = aws_route_table.myPriRT.id
}
resource "aws_route_table_association" "myprisn2_RTassoc" {
  subnet_id      = aws_subnet.myPriSN2.id
  route_table_id = aws_route_table.myPriRT.id
}
