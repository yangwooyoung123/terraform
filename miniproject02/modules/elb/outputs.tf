output "alb_dns_name" {
  value = aws_lb.myALB.dns_name
}
output "ec2_sg_id" {
  value = aws_security_group.myEC2SG.id
}