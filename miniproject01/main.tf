/*############################################################################
[미니 프로젝트 1] 

대략적인 작업 내용
* provier 설정 -> provider.tf에 작성
* VPC 설정
* Internet Gateway 설정
* Public subnet 설정
* Public Routing 설정
* Public Routing Table Association(Public subnet <-> Public Routing) 설정
* Public Security Group 설정

* AMI Data Source 설정
* SSH Key 생성
* EC2 Instance 생성

* User Data 
	* docker 설치
* 테스트 (SSH Connection 연결 -> docker 실행)

############################################################################*/

# 1) VPC 설정
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/vpc
resource "aws_vpc" "myVPC" {
  cidr_block           = "10.0.0.0/16"
  enable_dns_hostnames = true

  tags = {
    Name = "myVPC"
  }
}

# 2) Internet Gateway 생성 및 연결
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/internet_gateway
resource "aws_internet_gateway" "myIGW" {
  vpc_id = aws_vpc.myVPC.id

  tags = {
    Name = "myIGW"
  }
}

# 3) Subnet 생성
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/subnet
resource "aws_subnet" "myPubSN" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = "10.0.1.0/24"
  map_public_ip_on_launch = true # 퍼블릭 서브넷으로 지정 -> 따로 EC2 생성에서 공인 IP 옵션을 안넣어도 자동으로 만들어진다.
  tags = {
    Name = "myPubSN"
  }
}

# 4) Routing Table 생성 및 연결
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table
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

# 5) Public Routing Table Association(Public subnet <-> Public Routing) 설정
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/route_table_association
resource "aws_route_table_association" "myPubRTassoc" {
  subnet_id      = aws_subnet.myPubSN.id
  route_table_id = aws_route_table.myPubRT.id
}


# 6) EC2 생성
# 6-1) SG 생성
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group
resource "aws_security_group" "mySG" {
  name        = "mySG"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.myVPC.id

  tags = {
    Name = "mySG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_in_all" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  #   from_port         = 0
  #   to_port           = 0
  ip_protocol = "-1"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_ipv4" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # 모든 트래픽 허용
}

# 6-2) aws_ami data resource
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance
data "aws_ami" "myAMI" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"]
}

# 6-3) EC2 생성
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/instance
# ami
# SG
# key_name(개발자가 직접 만들어서 사용할 수 있도록) -> aws_key_pair
# user_data
resource "aws_key_pair" "developer" {
  key_name   = "developer-key"
  public_key = file("~/.ssh/id_ed25519.pub")
}

resource "aws_instance" "myDevEC2" {
  ami                    = data.aws_ami.myAMI.id
  instance_type          = "t3.micro"
  subnet_id              = aws_subnet.myPubSN.id
  vpc_security_group_ids = [aws_security_group.mySG.id]
  key_name               = "developer-key"

  tags = {
    Name = "myDevEC2"
  }
}