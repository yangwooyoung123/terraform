# PORT
variable "web_port" {
  type    = number
  default = 80
}

# PROTOCOL
variable "web_protocol" {
  type    = string
  default = "HTTP"
}

# GLOBAL
variable "vpc_id" {
  type = string
}

variable "alb_sg_id" {
  type = string
}

variable "pubSN_ids" {
  type = list(string) # AI 피드백
}