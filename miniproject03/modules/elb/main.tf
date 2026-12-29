/*
elb 모듈 작업 순서
1) 대상 그룹 생성
2) ALB 생성
3) 리스너 생성 (80 -> 대상 그룹)
*/

# 1) 대상 그룹 생성
# Resource: aws_lb_target_group
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_target_group

resource "aws_lb_target_group" "myALB-TG" {
  name     = "myALB-TG"
  port     = var.web_port
  protocol = var.web_protocol
  vpc_id   = var.vpc_id

  # AI 피드백
  target_type          = "ip"
  deregistration_delay = 30

  health_check {
    path = "/"
  }
}

# 2) ALB 생성
# Resource: aws_lb
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb
resource "aws_lb" "myALB" {
  name               = "myALB"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.alb_sg_id]
  subnets            = var.pubSN_ids
  # AI 피드백 - 삭제 방지가 켜져있으면 마지막 terraform destroy가 실패하고 ALB 요금이 계속 나갈수 있음
  #   enable_deletion_protection = true
}

# 3) 리스너 생성 (80 -> 대상 그룹)
# Resource: aws_lb_listener
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/lb_listener

resource "aws_lb_listener" "myALB_listener" {
  load_balancer_arn = aws_lb.myALB.arn
  port              = var.web_port
  protocol          = var.web_protocol

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.myALB-TG.arn
  }
}
