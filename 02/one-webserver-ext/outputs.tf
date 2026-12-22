#
# [실습2] (확장) 출력 변수 설정하기 - 변수를 파일에 저장하기
#

output "myinstance_public_ip" {
  description = "My instance Public Ip"
  value       = aws_instance.myinstance.public_ip
}