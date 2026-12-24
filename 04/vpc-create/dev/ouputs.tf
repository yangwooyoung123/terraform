output "vpc_id" {
  value = module.moduleVPC.vpc_id
}

output "subnet_id" {
  value = module.moduleVPC.subnet_id
}

output "public_ip" {
  value = module.moduleEC2.public_ip
}

output "ec2_url" {
  value = "http://${module.moduleEC2.public_ip}"
}
