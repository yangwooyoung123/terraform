#############################
# 1. Public Subnet에 NAT Gateway 추가
# 2. Private Subnet 생성
# 3. Private Subnet을 위한 Routing Table 생성 및 연결
#   + default route(NAT Gateway)
# 4. 보안 그룹 생성
# 5. EC2 인스턴스 생성
#   + AMI - Amazon Linux 2023 AMI
#   + 보안 그룹
#   + Private Subnet 지정
#   + keypair
#   + user_data
#############################

# 1. Public Subnet에 NAT Gateway 추가
#   + EIP(탄력적 IP) 추가하고 NAT Gateway추가/EIP 할당
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/eip
resource "aws_eip" "myEIP" {
  domain = "vpc"

  tags = {
    Name = "myEIP"
  }
}
#   + NAT Gateway 추가
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/nat_gateway
resource "aws_nat_gateway" "myNAT-GW" {
  allocation_id = aws_eip.myEIP.id
  subnet_id     = aws_subnet.myPubSN.id

  tags = {
    Name = "myNAT-GW"
  }

  depends_on = [aws_internet_gateway.myIGW]
}

# 2. Private Subnet 생성
resource "aws_subnet" "myPriSN" {
  vpc_id                  = aws_vpc.myVPC.id
  cidr_block              = "10.0.2.0/24"
  map_public_ip_on_launch = false
  tags = {
    Name = "myPriSN"
  }
}

# 3. Private Subnet을 위한 Routing Table 생성 및 연결
resource "aws_route_table" "myPriRT" {
  vpc_id = aws_vpc.myVPC.id

  route {
    cidr_block     = "0.0.0.0/0"
    nat_gateway_id = aws_nat_gateway.myNAT-GW.id
  }

  tags = {
    Name = "myPriRT"
  }
}
resource "aws_route_table_association" "myPriRTassoc" {
  subnet_id      = aws_subnet.myPriSN.id
  route_table_id = aws_route_table.myPriRT.id
}

# 4. 보안 그룹 생성
resource "aws_security_group" "myPriSG" {
  name        = "myPriSG"
  description = "Allow 80,22 inbound traffic and all outbound traffic"
  vpc_id      = aws_vpc.myVPC.id

  tags = {
    Name = "myPriSG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_myPriSG_80" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_ingress_rule" "allow_myPriSG_22" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_egress_rule" "allow_out_myPriSG_ipv4" {
  security_group_id = aws_security_group.myPriSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # 모든 트래픽
}

# 5. EC2 인스턴스 생성
#   + AMI - Amazon Linux 2023 AMI
#   + 보안 그룹
#   + Private Subnet 지정
#   + keypair
#   + user_data

resource "aws_instance" "myPriEC2" {
  ami                         = data.aws_ami.myAMI.id
  instance_type               = "t3.micro"
  subnet_id                   = aws_subnet.myPriSN.id
  key_name                    = aws_key_pair.myKeypair2.key_name
  vpc_security_group_ids      = [aws_security_group.myPriSG.id]
  associate_public_ip_address = false

  user_data_replace_on_change = true
  user_data                   = <<-EOF
  #!/bin/bash
  dnf install -y httpd
  echo "MY WEB" > /var/www/html/index.html
  systemctl start httpd
  EOF

  tags = {
    Name = "myPriEC2"
  }
}