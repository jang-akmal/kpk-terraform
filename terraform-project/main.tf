module "vpc" {
  source               = "./modules/vpc"
  project_name         = var.project_name
  environment          = var.environment
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidrs
  private_subnet_cidrs = var.private_subnet_cidrs
  tags                 = local.common_tags
}

module "ec2" {
  source            = "./modules/ec2"
  project_name      = var.project_name
  environment       = var.environment
  vpc_id            = module.vpc.vpc_id
  subnet_id         = module.vpc.public_subnet_ids[0]
  allowed_ssh_cidr  = var.allowed_ssh_cidr
  ami_id            = var.ec2_ami_id
  instance_type     = var.ec2_instance_type
  key_name          = var.ec2_key_name
  tags              = local.common_tags
}

module "rds" {
  source                = "./modules/rds"
  project_name          = var.project_name
  environment           = var.environment
  vpc_id                = module.vpc.vpc_id
  vpc_cidr              = var.vpc_cidr
  private_subnet_ids    = module.vpc.private_subnet_ids
  db_identifier         = "kpk-database"
  db_name               = "kpkdb"
  engine                = var.rds_engine
  engine_version        = var.rds_engine_version
  instance_class        = var.rds_instance_class
  allocated_storage     = var.rds_allocated_storage
  username              = var.rds_username
  password              = var.rds_password
  db_allowed_sg_ids     = length(var.db_allowed_sg_ids) > 0 ? var.db_allowed_sg_ids : [module.ec2.instance_sg_id]
  tags                  = local.common_tags
}