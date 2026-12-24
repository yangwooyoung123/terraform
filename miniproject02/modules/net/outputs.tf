output "vpc_id" {
  value = aws_vpc.myVPC.id
}

output "pubsn1_id" {
  value = aws_subnet.myPubSN1.id
}

output "pubsn2_id" {
  value = aws_subnet.myPubSN2.id
}

output "prisn1_id" {
  value = aws_subnet.myPriSN1.id
}
output "prisn2_id" {
  value = aws_subnet.myPriSN2.id
}
