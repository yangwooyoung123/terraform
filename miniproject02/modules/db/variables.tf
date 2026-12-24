# VPC, Subnet ID
variable "vpc_id" {
  type = string
}

variable "prisn1_id" {
  type = string
}
variable "prisn2_id" {
  type = string
}

variable "ec2_sg_id" {
  type = string
}

# PORT
variable "db_port" {
  default = "3306"
}

# Security Group
variable "dbsg_tag" {
  default = { Name = "myDBSG" }
}

# DB Subnet Group
variable "dbsnsg_tag" {
  default = { Name = "myDBSN_SG" }
}

# DB Cluster
variable "db_username" {
  type = string
}
variable "db_password" {
  type      = string
  sensitive = true
}

# Cluster Instance
variable "db_instance_class" {
  default = "db.t3.medium"
}