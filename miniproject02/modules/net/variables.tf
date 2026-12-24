# VPC
variable "vpc_cidr" {
  default = "10.0.0.0/16"
}
variable "vpc_tag" {
  default = { Name = "myVPC" }
}

# Internet Gateway
variable "igw_tag" {
  default = { Name = "myIGW" }
}

# availability_zone
variable "availability_zone1" {
  default = "ap-northeast-2a"
}
variable "availability_zone2" {
  default = "ap-northeast-2c"
}

# Subnet_cidr
variable "pubsn1_cidr" {
  default = "10.0.1.0/24"
}

variable "pubsn2_cidr" {
  default = "10.0.2.0/24"
}

variable "prisn1_cidr" {
  default = "10.0.11.0/24"
}

variable "prisn2_cidr" {
  default = "10.0.12.0/24"
}

# Subnet_tag
variable "pubsn1_tag" {
  default = { Name = "myPubSN1" }
}
variable "pubsn2_tag" {
  default = { Name = "myPubSN2" }
}
variable "prisn1_tag" {
  default = { Name = "myPriSN1" }
}
variable "prisn2_tag" {
  default = { Name = "myPriSN2" }
}

# NAT Gateway
variable "eip_tag" {
  default = { Name = "myEIP" }
}
variable "natgw_tag" {
  default = { Name = "myNAT-GW" }
}

# Routing Table
variable "pubrt_cidr" {
  default = "0.0.0.0/0"
}
variable "prirt_cidr" {
  default = "0.0.0.0/0"
}
variable "pubrt_tag" {
  default = { Name = "myPubRT" }
}
variable "prirt_tag" {
  default = { Name = "myPriRT" }
}
