variable "aws_region" {
  default = "ap-northeast-2"
}

# AI 피드백 - 조건식으로 검사
variable "desired_count" {
  type    = number
  default = 3

  validation {
    condition     = var.desired_count >= 1
    error_message = "desired_count는 1 이상이어야 합니다."
  }
}

variable "github_repo" {
  type    = string
  default = "yangwooyoung123/myrepo"
}

variable "github_branch" {
  type    = string
  default = "main"
}

variable "enable_pipeline" {
  type    = bool
  default = true # GitHub 연결 승인 후 true로 변경
}