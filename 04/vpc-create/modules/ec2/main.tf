# SG 생성
resource "aws_security_group" "mySG" {
  name        = "mySG"
  description = "Allow TLS inbound traffic and all outbound traffic"
  # VPC는 vpc 모듈에 있음 다른 곳에 사용할려면 output에 넣어 놔야
  # 트러블 슈팅 (노션 참조: vpc/outputs -> dev/main -> ec2/varaibles -> ec2/main)
  vpc_id = var.vpc_id
  tags   = var.sg_tag
}

resource "aws_vpc_security_group_ingress_rule" "mySG_in_22" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 22
  ip_protocol       = "tcp"
  to_port           = 22
}

resource "aws_vpc_security_group_ingress_rule" "mySG_in_80" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  ip_protocol       = "tcp"
  to_port           = 80
}

resource "aws_vpc_security_group_egress_rule" "mySG_out_all" {
  security_group_id = aws_security_group.mySG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # semantically equivalent to all ports
}


# EC2 생성
# * AMI
# * subnet_id
# * key_name
# * security group
# * user_data

data "aws_ami" "myAMI" {
  most_recent = true

  filter {
    name = "name"
    # al2023-ami-2023.12.20261219.0-kernel-6.18-x86_64
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }

  owners = ["137112412989"] # Canonical
}

resource "aws_instance" "myEC2" {
  ami                    = data.aws_ami.myAMI.id
  instance_type          = "t3.micro"
  subnet_id              = var.subnet_id
  key_name               = "my-keypair"
  user_data              = file("user_data.sh") #/vpc-create/dev/user_data.sh 파일이 여기에 존재해야함 ec2 폴더 내에 생성하면 에러!
  vpc_security_group_ids = [aws_security_group.mySG.id]
  tags                   = var.ec2_tag
}
