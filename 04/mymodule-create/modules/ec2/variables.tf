variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "sg_tag" {
  default = { Name : "mySG" }
}

variable "key_name" {
  description = "AWS 등록할 키페어 이름"
  type        = string
  default     = "developer-key"
}

variable "public_key_path" {
  description = "사용자 공개키 경로"
  type        = string
  default     = "~/.ssh/id_ed25519.pub"
}

variable "ec2_tag" {
  default = { Name = "myEC2" }
}