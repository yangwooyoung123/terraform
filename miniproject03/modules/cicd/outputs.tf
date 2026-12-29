output "ecr_repository_url" {
  value = aws_ecr_repository.myECRRepo.repository_url
}

output "connection_status" {
  value = aws_codeconnections_connection.myGitHub.connection_status
}