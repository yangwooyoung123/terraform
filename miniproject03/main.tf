module "net" {
  source = "./modules/net"
}

module "elb" {
  source    = "./modules/elb"
  vpc_id    = module.net.vpc_id
  alb_sg_id = module.net.alb_sg_id
  pubSN_ids = module.net.pubSN_ids
}

module "ecs" {
  source           = "./modules/ecs"
  target_group_arn = module.elb.target_group_arn
  pubSN_ids        = module.net.pubSN_ids
  ecs_sg_id        = module.net.ecs_sg_id
  # ecs/outputs.tf
  desired_count = var.desired_count
}

module "cicd" {
  source = "./modules/cicd"

  execution_role_arn = module.ecs.execution_role_arn
  cluster_name       = module.ecs.cluster_name
  service_name       = module.ecs.service_name
  github_repo        = var.github_repo
  github_branch      = var.github_branch
  enable_pipeline    = var.enable_pipeline
}

