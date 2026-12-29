output "vpc_id" {
  value = aws_vpc.myVPC.id
}

output "pubSN_ids" {
  value = values(aws_subnet.myPubSN)[*].id
}

output "alb_sg_id" {
  value = aws_security_group.mySG["alb-sg"].id
}

output "ecs_sg_id" {
  value = aws_security_group.mySG["ecs-sg"].id
}