# webserver-cluster에서 terraform_remote_state로 참조할 값
output "address" {
  description = "Connect to the database at this endpoint"
  value       = aws_db_instance.myDBinstance.address
}

output "port" {
  description = "The port the database is listening on"
  value       = aws_db_instance.myDBinstance.port
}
