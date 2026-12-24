variable "aws_region" {
  description = "AWS Region"
  type        = string
  default     = "us-east-2"
}

variable "myALB_SG_tag" {
  description = "AWS ALB SG tag"
  type        = map(string)
  default = {
    Name = "myALB_SG"
  }
}

variable "web_port" {
  description = "HTTP port"
  type        = number
  default     = 80
}

variable "ssh_port" {
  description = "SSH port"
  type        = number
  default     = 22
}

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

variable "launch_template_version" {
  description = "Launch Template version"
  type        = number
  default     = 1
}