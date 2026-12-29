output "cluster_name" {
  value = aws_ecs_cluster.mycluster.name
}

output "service_name" {
  value = aws_ecs_service.myweb-svc.name
}

output "execution_role_arn" {
  value = aws_iam_role.myecsTaskExecutionRole.arn
}