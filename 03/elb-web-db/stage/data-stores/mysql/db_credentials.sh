# 사용법: source db_credentials.sh  (bash에서 실행)
# 비밀번호가 Git에 올라가지 않도록 파일에 적지 않고 입력받는다.
read -r -p "DB username: " TF_VAR_db_user
read -r -s -p "DB password (8자 이상): " TF_VAR_db_password
echo
export TF_VAR_db_user TF_VAR_db_password
