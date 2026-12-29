# PORT
variable "web_port" {
  type    = number
  default = 80
}

# GLOBAL
variable "target_group_arn" {
  type = string
}

variable "pubSN_ids" {
  type = list(string) # AI 피드백
}

variable "ecs_sg_id" {
  type = string
}

# Task
variable "container_name" {
  type    = string
  default = "myweb"
}

# ECS Service
variable "desired_count" {
  type    = number
  default = 3
}

variable "initial_image" {
  type    = string
  default = "public.ecr.aws/docker/library/httpd:2.4"
}