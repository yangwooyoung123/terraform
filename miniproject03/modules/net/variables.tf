# PORT
variable "web_port" {
  type    = number
  default = 80
}

# VPC
variable "vpc_tag" {
  default = { Name = "myVPC" }
}

variable "vpc_cidr" {
  default = "10.0.0.0/16"
}

# Internet Gateway
variable "igw_tag" {
  default = { Name = "myIGW" }
}

# Public Subnet
variable "public_subnets" {
  type = map(object({
    cidr = string
    az   = string
  }))

  default = {
    "myPubSN-1" = {
      cidr = "10.0.1.0/24"
      az   = "ap-northeast-2a"
    }
    "myPubSN-2" = {
      cidr = "10.0.2.0/24"
      az   = "ap-northeast-2c"
    }
  }
}

# Public Routing Table
variable "pubRT_tag" {
  default = { Name = "myPubRT" }
}

# Security Group
variable "security_group" {
  type = map(string)
  default = {
    "alb-sg" = "Allow HTTP from internet"
    "ecs-sg" = "Allow HTTP from ALB"
  }
}