/*
1) ALB용 Security Group 생성 - 외부에서 오는 80 허용
2) EC2용 Security Group 생성 - ALB Security Group에서 오는 80만 허용
3) Target Group 생성
4) ALB 생성 - Public Subnet 1, 2번에 연결
5) ALB Listener 생성 - 80 요청을 Target Group으로 전달
6) AMI 조회 - Amazon Linux 2023 (Data Source)
7) Launch Template 생성 - EC2용 Security Group, user_data 연결
8) Auto Scaling Group 생성 - Private Subnet 1, 2번에 EC2 2대, Target Group 연결
*/

# 1) ALB용 Security Group 생성 - 외부에서 오는 80 허용
# Resource: aws_security_group 
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group
resource "aws_security_group" "myALBSG" {
  name        = "myALBSG"
  description = "Allow HTTP inbound traffic and all outbound traffic"
  vpc_id      = var.vpc_id
  tags        = var.albsg_tag
}
resource "aws_vpc_security_group_ingress_rule" "allow_alb_in_80" {
  security_group_id = aws_security_group.myALBSG.id
  cidr_ipv4         = "0.0.0.0/0"
  from_port         = var.web_port
  ip_protocol       = "tcp"
  to_port           = var.web_port
}
resource "aws_vpc_security_group_egress_rule" "allow_alb_put_all" {
  security_group_id = aws_security_group.myALBSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # 모든 트래픽에 대해 허용
}

# 2) EC2용 Security Group 생성 - ALB Security Group에서 오는 80만 허용
# Resource: aws_security_group  aws_security_group 
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group
resource "aws_security_group" "myEC2SG" {
  name        = "myEC2SG"
  description = "Allow HTTP from ALB and all outbound traffic"
  vpc_id      = var.vpc_id
  tags        = var.ec2sg_tag
}
# 인바운드: ALB SG에서 오는 80만 허용
resource "aws_vpc_security_group_ingress_rule" "allow_ec2_in_80" {
  security_group_id            = aws_security_group.myEC2SG.id
  referenced_security_group_id = aws_security_group.myALBSG.id
  from_port                    = var.web_port
  ip_protocol                  = "tcp"
  to_port                      = var.web_port
}
resource "aws_vpc_security_group_egress_rule" "allow_ec2_put_all" {
  security_group_id = aws_security_group.myEC2SG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" # 모든 트래픽에 대해 허용
}

# 3) Target Group 생성
# Resource: aws_lb_target_group
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group
resource "aws_lb_target_group" "myALB_TG" {
  name     = "myALB-TG"
  port     = var.web_port
  protocol = "HTTP"
  vpc_id   = var.vpc_id
}
# 4) ALB 생성 - Public Subnet 1, 2번에 연결
# Resource: aws_lb
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb
resource "aws_lb" "myALB" {
  name               = "myALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [aws_security_group.myALBSG.id]
  subnets            = [var.pubsn1_id, var.pubsn2_id]
  tags               = var.alb_tag
}

# 5) ALB Listener 생성 - 80 요청을 Target Group으로 전달
# Resource: aws_lb_listener
resource "aws_lb_listener" "myALB_listner" {
  load_balancer_arn = aws_lb.myALB.arn
  port              = var.web_port
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myALB_TG.arn
  }
}

# 6) AMI 조회 - Amazon Linux 2023 (Data Source)
# data: aws_ami
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/data-sources/ami
data "aws_ami" "amazonAMI" {
  most_recent = true
  filter {
    name   = "name"
    values = ["al2023-ami-2023.*.0-kernel-6.18-x86_64"]
  }
  filter {
    name   = "virtualization-type" # 가상화 유형
    values = ["hvm"]
  }
  owners = ["137112412989"] # AMI -> 소유자 계정
}

# 7) Launch Template 생성 - EC2용 Security Group, user_data 연결
# Resource: aws_launch_template
resource "aws_launch_template" "myLT" {
  name                   = "myLT"
  image_id               = data.aws_ami.amazonAMI.id
  instance_type          = "t3.micro"
  key_name               = "mykeypair"
  vpc_security_group_ids = [aws_security_group.myEC2SG.id]
  user_data              = filebase64("${path.root}/user_data.sh")
}

# 8) Auto Scaling Group 생성 - Private Subnet 1, 2번에 EC2 2대, Target Group 연결
# Resource: aws_autoscaling_group
# [참고] http://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/autoscaling_group
resource "aws_autoscaling_group" "myASG" {
  name                = "myASG"
  max_size            = var.asg_max_size
  min_size            = var.asg_min_size
  health_check_type   = "ELB"
  vpc_zone_identifier = [var.prisn1_id, var.prisn2_id]

  # 아래 내용은 aws_lb_target_group을 설정한 후 반드시 등록 해 주어야 한다.
  target_group_arns = [aws_lb_target_group.myALB_TG.arn]
  depends_on        = [aws_lb_target_group.myALB_TG]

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