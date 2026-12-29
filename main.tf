module "network" {
  source = "./modules/network"

  project_name       = var.project_name
  environment        = var.environment
  vpc_cidr           = var.vpc_cidr
  public_subnet_cidr = var.public_subnet_cidr
}

module "storage" {
  source = "./modules/storage"

  project_name = var.project_name
  environment  = var.environment
}

module "compute" {
  source = "./modules/compute"

  project_name        = var.project_name
  environment         = var.environment
  subnet_id           = module.network.public_subnet_id
  vpc_id              = module.network.vpc_id
  instance_type       = var.instance_type
  artifact_bucket     = module.storage.bucket_name
  artifact_bucket_arn = module.storage.bucket_arn
}
