variable "db_name" {
  description = "The name of the database"
  type        = string
  default     = "mydb"
}

# dbuser, dbpassword는 db_credentials.sh에서 TF_VAR_ 환경변수로 전달한다.
variable "db_user" {
  description = "The username for the database"
  type        = string
  sensitive   = true
}

variable "db_password" {
  description = "The password for the database"
  type        = string
  sensitive   = true
}
