terraform {
  backend "s3" {
    bucket       = "ywy-bucket-0527"
    key          = "stage/services/webserver-cluster/terraform.tfstate"
    region       = "us-east-2"
    use_lockfile = true
  }
}

provider "aws" {
  region = "us-east-2"
}

#################################
# 0. 기본 인프라
#################################
# mysql 폴더의 output(address, port)을 읽어온다.
data "terraform_remote_state" "db" {
  backend = "s3"
  config = {
    bucket = "ywy-bucket-0527"
    key    = "stage/data-stores/mysql/terraform.tfstate"
    region = "us-east-2"
  }
}

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

#################################
# 1. ALB
#################################
# 1) SG 생성
resource "aws_security_group" "myALB_SG" {
  name        = "myALB_SG"
  description = "Allow 80/tcp inbound traffic and all outbound traffic"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "myALB_SG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_80_myALB" {
  security_group_id = aws_security_group.myALB_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = 80
  to_port           = 80
  ip_protocol       = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_myALB" {
  security_group_id = aws_security_group.myALB_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 2) TG 생성
resource "aws_lb_target_group" "myALB_TG" {
  name     = "myALB-TG"
  port     = 80
  protocol = "HTTP"
  vpc_id   = data.aws_vpc.default.id
}

# 3) LB 생성
resource "aws_lb" "myALB" {
  name               = "myALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.myALB_SG.id]
  subnets            = data.aws_subnets.default.ids
}

# 4) LB listener 구성
resource "aws_lb_listener" "myALB_listener" {
  load_balancer_arn = aws_lb.myALB.arn
  port              = 80
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myALB_TG.arn
  }
}

#################################
# 2. ASG
#################################
# 1) SG 생성 - ALB에서 오는 80번 트래픽만 허용
resource "aws_security_group" "myASG_SG" {
  name        = "myASG_SG"
  description = "Allow 80/tcp from ALB and all outbound traffic"
  vpc_id      = data.aws_vpc.default.id

  tags = {
    Name = "myASG_SG"
  }
}

resource "aws_vpc_security_group_ingress_rule" "allow_80_myASG" {
  security_group_id            = aws_security_group.myASG_SG.id
  referenced_security_group_id = aws_security_group.myALB_SG.id
  from_port                    = 80
  to_port                      = 80
  ip_protocol                  = "tcp"
}

resource "aws_vpc_security_group_egress_rule" "allow_all_traffic_myASG" {
  security_group_id = aws_security_group.myASG_SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1"
}

# 2) launch template 생성
data "aws_ami" "amazon_linux_2023" {
  most_recent = true
  owners      = ["137112412989"]

  filter {
    name   = "name"
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }
}

resource "aws_launch_template" "myLT" {
  name                   = "myLT"
  image_id               = data.aws_ami.amazon_linux_2023.id
  instance_type          = "t3.micro"
  vpc_security_group_ids = [aws_security_group.myASG_SG.id]

  # DB 정보를 user-data.sh의 변수로 전달한다.
  user_data = base64encode(templatefile("${path.module}/user-data.sh", {
    db_address = data.terraform_remote_state.db.outputs.address
    db_port    = data.terraform_remote_state.db.outputs.port
  }))
}

# 3) ASG 생성
resource "aws_autoscaling_group" "myASG" {
  name                = "myASG"
  min_size            = 2
  max_size            = 2
  health_check_type   = "ELB"
  vpc_zone_identifier = data.aws_subnets.default.ids
  target_group_arns   = [aws_lb_target_group.myALB_TG.arn]

  launch_template {
    id      = aws_launch_template.myLT.id
    version = aws_launch_template.myLT.latest_version
  }

  tag {
    key                 = "Name"
    value               = "myASG"
    propagate_at_launch = true
  }
}

#################################
# 3. 웹 서버 -> DB(3306) 허용
#################################
# DB는 default 보안 그룹을 사용하고 있다.
data "aws_security_group" "default" {
  name   = "default"
  vpc_id = data.aws_vpc.default.id
}

resource "aws_vpc_security_group_ingress_rule" "db_from_web" {
  security_group_id            = data.aws_security_group.default.id
  referenced_security_group_id = aws_security_group.myASG_SG.id
  from_port                    = data.terraform_remote_state.db.outputs.port
  to_port                      = data.terraform_remote_state.db.outputs.port
  ip_protocol                  = "tcp"
}
