/*
1) net module
● VPC 생성
● IGW 생성 및 VPC 연결
● Public Subnet 생성
● Routing Table 생성 및 Public Subnet에 연결
*/

# 1) VPC 생성
# * 퍼블릭 DNS 할당
resource "aws_vpc" "myVPC" {
  cidr_block           = var.vpc_cidr
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  tags                 = var.vpc_tag
}

#2) IGW 생성 및 VPC 연결
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id
  tags   = var.igw_tag
}

# 3) Public Subnet 생성
resource "aws_subnet" "myPubSN" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = var.pubsn_cidr
  map_public_ip_on_launch = true
  tags                    = var.pubsn_tag
}

resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }
  tags = var.pubrt_tag
}

resource "aws_route_table_association" "myPubRTassoc" {
  subnet_id      = aws_subnet.myPubSN.id
  route_table_id = aws_route_table.myPubRT.id
}
