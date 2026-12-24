provider "aws" {
  region = "us-east-2"
}

module "moduleVPC" {
  source = "../modules/vpc"

  # 아래의 코드를 채우기 전에 먼저 modules/vpc를 만든 후 작성해야함
  vpc_cidr   = "172.16.0.0/16"
  pubsn_cidr = "172.16.1.0/24"
}

module "moduleEC2" {
  source    = "../modules/ec2"
  vpc_id    = module.moduleVPC.vpc_id    # vpc/outputs(vpc_id) → ec2/variables → ec2/main
  subnet_id = module.moduleVPC.subnet_id # vpc/outputs(subnet_id) → ec2/variables → ec2/main
}