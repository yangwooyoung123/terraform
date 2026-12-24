output "db_writer_endpoint" {
  value = aws_rds_cluster.myDB.endpoint
}
output "db_reader_endpoint" {
  value = aws_rds_cluster.myDB.reader_endpoint
}