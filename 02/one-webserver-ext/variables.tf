#
# [실습2] (확장) 입력변수 설정하기 - 변수를 파일에 저장하기
#

variable "security_group_name" {
  description = "My SG name"
  type        = string
  default     = "allow_80"
}

variable "web_port" {
  description = "My Web server Port"
  type        = number
  default     = 80
}