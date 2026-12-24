/*
1) DB용 Security Group 생성 - EC2 Security Group에서 오는 3306만 허용
2) DB Subnet Group 생성 - Private Subnet 1, 2번 연결
3) Aurora MySQL Cluster 생성 - DB 이름, 계정, Security Group, Subnet Group 연결
4) Cluster Instance 2개 생성 - 클러스터에 연결
*/

# 1) DB용 Security Group 생성 - EC2 Security Group에서 오는 3306만 허용
# Resource: aws_security_group
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/security_group
resource "aws_security_group" "myDBSG" {
  name        = "myDBSG"
  description = "Allow MySQL from EC2 and all outbound traffic"
  vpc_id      = var.vpc_id
  tags        = var.dbsg_tag
}
# 인바운드: EC2 SG에서 오는 3306만 허용
resource "aws_vpc_security_group_ingress_rule" "allow_db_in_3306" {
  security_group_id            = aws_security_group.myDBSG.id
  referenced_security_group_id = var.ec2_sg_id
  from_port                    = var.db_port
  ip_protocol                  = "tcp"
  to_port                      = var.db_port
}
resource "aws_vpc_security_group_egress_rule" "allow_ec2_put_all" {
  security_group_id = aws_security_group.myDBSG.id
  cidr_ipv4         = "0.0.0.0/0"
  ip_protocol       = "-1" #모든 트래픽에 대해 허용
}

# 2) DB Subnet Group 생성 - Private Subnet 1, 2번 연결
# Resource: aws_db_subnet_group
# [참고] http://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/db_subnet_group
resource "aws_db_subnet_group" "myDBSN_SG" {
  name       = "mydb-subnet-group"
  subnet_ids = [var.prisn1_id, var.prisn2_id]
  tags       = var.dbsnsg_tag
}

# 3) Aurora MySQL Cluster 생성 - DB 이름, 계정, Security Group, Subnet Group 연결
# Resource: aws_rds_cluster: engine = "aurora-mysql"
resource "aws_rds_cluster" "myDB" {
  cluster_identifier      = "aurora-cluster-demo"
  engine                  = "aurora-mysql"
  engine_version          = "8.0.mysql_aurora.3.10.3"
  db_subnet_group_name    = aws_db_subnet_group.myDBSN_SG.name
  vpc_security_group_ids  = [aws_security_group.myDBSG.id]
  skip_final_snapshot     = true
  database_name           = "mydb"
  master_username         = var.db_username
  master_password         = var.db_password
  backup_retention_period = 5
  preferred_backup_window = "07:00-09:00"
}


# 4) Cluster Instance 2개 생성 - 클러스터에 연결
# Resource: aws_rds_cluster_instance
# [참고] https://registry.terraform.io/providers/hashicorp/aws/latest/docs/resources/rds_cluster_instance
resource "aws_rds_cluster_instance" "myDB_instance1" {
  identifier         = "mydb-instance-1"
  cluster_identifier = aws_rds_cluster.myDB.id
  engine             = aws_rds_cluster.myDB.engine
  engine_version     = aws_rds_cluster.myDB.engine_version
  instance_class     = var.db_instance_class
}

resource "aws_rds_cluster_instance" "myDB_instance2" {
  identifier         = "mydb-instance-2"
  cluster_identifier = aws_rds_cluster.myDB.id
  engine             = aws_rds_cluster.myDB.engine
  engine_version     = aws_rds_cluster.myDB.engine_version
  instance_class     = var.db_instance_class
}