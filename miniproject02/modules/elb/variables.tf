# VPC, Subnet ID
variable "vpc_id" {
  type = string
}

variable "pubsn1_id" {
  type = string
}

variable "pubsn2_id" {
  type = string
}

variable "prisn1_id" {
  type = string
}
variable "prisn2_id" {
  type = string
}

# PORT
variable "web_port" {
  default = "80"
}

# Security Group
variable "albsg_tag" {
  default = { Name = "myALBSG" }
}

variable "ec2sg_tag" {
  default = { Name = "myEC2SG" }
}

# ALB
variable "alb_tag" {
  default = { Name = "myALB" }
}
# ASG
variable "asg_min_size" {
  description = "ASG Min size"
  type        = number
  default     = 2
}

variable "asg_max_size" {
  description = "ASG Max size"
  type        = number
  default     = 2
}
