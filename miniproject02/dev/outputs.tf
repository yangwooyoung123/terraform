output "alb_dns_name" {
  value = module.moduleELB.alb_dns_name
}

output "db_writer_endpoint" {
  value = module.moduleDB.db_writer_endpoint
}
output "db_reader_endpoint" {
  value = module.moduleDB.db_reader_endpoint
}