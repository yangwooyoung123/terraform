#############################
# provider
#############################
# 0. provider
# 1. VPC 생성
# 2. IGW 생성 및 VPC에 연결
# 3. Public Subnet 생성
# 4. Punlic Routing Table 생성 및 연결

# provider 설정
provider "aws" {
  region = "us-east-2"
}

# 1. VPC 생성
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc
# + VPC CIDR block: 10.0.0.0/16
# + 퍼블릭 서브넷을 생성할거라 DNS 호스트 이름 활성화를 해야함 -> enable_dns_hostnames
resource "aws_vpc" "myVPC" {
  cidr_block           = "10.0.0.0/16"
  instance_tenancy     = "default"
  enable_dns_hostnames = true
  tags = {
    Name = "myVPC"
  }
}

# 2. IGW 생성 및 VPC에 연결
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id

  tags = {
    Name = "myIGW"
  }
}

# 3. Public Subnet 생성
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet
# + 퍼블릭 IPv4 주소 자동 할당을 해야함 -> map_public_ip_on_launch
resource "aws_subnet" "myPubSN" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true

  tags = {
    Name = "myPubSN"
  }
}

# 4. Public Routing Table 생성 및 연결
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table
# 퍼블릭 라우팅 테이블이라 인터넷 게이트웨이랑 연결해야함
resource "aws_route_table" "myPubRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.myIGW.id
  }

  tags = {
    Name = "myPubRT"
  }
}
# 서브넷과 라우팅 테이블은 연결
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association
resource "aws_route_table_association" "myPubRTassoc" {
  subnet_id      = aws_subnet.myPubSN.id
  route_table_id = aws_route_table.myPubRT.id
}

