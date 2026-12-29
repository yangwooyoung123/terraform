output "alb_dns_name" {
  value = module.elb.alb_dns_name
}

output "ecr_repository_url" {
  value = module.cicd.ecr_repository_url
}

output "connection_status" {
  value = module.cicd.connection_status
}