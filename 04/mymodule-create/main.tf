provider "aws" {
  region = "us-east-2"
}

module "moduleVPC" {
  source = "./modules/net"
}

module "moduleEC2" {
  source = "./modules/ec2"

  vpc_id    = module.moduleVPC.vpc_id
  subnet_id = module.moduleVPC.subnet_id
}