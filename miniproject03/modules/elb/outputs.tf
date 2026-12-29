output "alb_dns_name" {
  value = aws_lb.myALB.dns_name
}

output "target_group_arn" {
  value      = aws_lb_target_group.myALB-TG.arn
  depends_on = [aws_lb_listener.myALB_listener]
}