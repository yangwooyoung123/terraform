terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.75"
    }
  }
}

module "moduleVPC" {
  source = "../modules/net"
}

module "moduleELB" {
  source = "../modules/elb"
  # NAT, Routing까지 다 만든 이후에 EC2 생성
  depends_on = [module.moduleVPC]
  vpc_id     = module.moduleVPC.vpc_id
  pubsn1_id  = module.moduleVPC.pubsn1_id
  pubsn2_id  = module.moduleVPC.pubsn2_id
  prisn1_id  = module.moduleVPC.prisn1_id
  prisn2_id  = module.moduleVPC.prisn2_id
}

module "moduleDB" {
  source      = "../modules/db"
  vpc_id      = module.moduleVPC.vpc_id
  prisn1_id   = module.moduleVPC.prisn1_id
  prisn2_id   = module.moduleVPC.prisn2_id
  ec2_sg_id   = module.moduleELB.ec2_sg_id
  db_username = var.db_username
  db_password = var.db_password
}