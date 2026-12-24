/*
2) ec2 module
● Security Group 생성
● Keypair 생성
● 새로 생성한 VPC/Public Subnet에 EC2 인스턴스 생성
*/

# 1) Security Group 생성
resource "aws_security_group" "mySG" {
  name        = "mySG"
  description = "Allow TLS inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id
  tags        = var.sg_tag
}

resource "aws_vpc_security_group_ingress_rule" "allow_in_22" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "allow_in_88" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "allow_out_all" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}

# 2) key-pair 생성
resource "aws_key_pair" "developer" {
  key_name   = var.key_name
  public_key = file(pathexpand(var.public_key_path))
}

# 3) 인스턴스 생성
data "aws_ami" "amazonAMI" {
  most_recent = true

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"] # Canonical
}

resource "aws_instance" "myEC2" {
  ami                    = data.aws_ami.amazonAMI.id
  instance_type          = "t3.micro"
  subnet_id              = var.subnet_id
  key_name               = aws_key_pair.developer.key_name
  user_data              = file("user_data.sh")
  vpc_security_group_ids = [aws_security_group.mySG.id]
  tags                   = var.ec2_tag
}
