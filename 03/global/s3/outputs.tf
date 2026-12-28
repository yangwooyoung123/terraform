# tf@main:~/tf/03/global/s3$ tf state list
# aws_s3_bucket.myTFstate
# tf@main:~/tf/03/global/s3$ tf state show aws_s3_bucket.myTFstate
# # aws_s3_bucket.myTFstate:
# resource "aws_s3_bucket" "myTFstate" {
#     acceleration_status         = null
#     arn                         = "arn:aws:s3:::ywy-bucket-0527"
#     bucket                      = "ywy-bucket-0527"
#     bucket_domain_name          = "ywy-bucket-0527.s3.amazonaws.com

output "s3_bucket_arn" {
  value = aws_s3_bucket.myTFstate.arn
}

output "s3_bucket_id" {
  value = aws_s3_bucket.myTFstate.id
}