# ================================
# Provider
# ================================
provider "aws" {
  region = var.region
}

# ================================
# Data source AZ
# ================================
data "aws_availability_zones" "available" {}

# ================================
# NETWORK MODULE
# ================================
module "network" {
  source               = "../../modules/network"
  region               = var.region
  vpc_cidr             = var.vpc_cidr
  allowed_ssh_cidr     = var.allowed_ssh_cidr
  availability_zones   = data.aws_availability_zones.available.names
  public_subnet_cidrs  = ["10.2.1.0/24", "10.2.2.0/24"]
  private_subnet_cidrs = ["10.2.10.0/24", "10.2.11.0/24"]
  project_name         = var.project_name
  env                  = var.env
  tags = {
    project = var.project_name
    env     = var.env
  }
}

# ================================
# COMPUTE MODULE (EC2)
# ================================
module "compute" {
  source = "../../modules/compute"

  ami                   = var.ami
  instance_type         = var.instance_type
  instance_count        = var.instance_count

  subnet_id             = module.network.private_subnet_ids[0]
  vpc_security_group_ids = [module.network.main_sg_id]   # ← corrigé
  vpc_id                = module.network.vpc_id         # ← corrigé

  project_name          = var.project_name
  env                   = var.env

  tags = {
    Project = var.project_name
    Env     = var.env
  }
}

# ================================
# LOAD BALANCER MODULE
# ================================
module "load_balancer" {
  source = "../../modules/load_balancer"

  name               = "${var.project_name}-lb-${var.env}"
  subnet_ids         = module.network.public_subnet_ids
  security_group_ids = [module.network.main_sg_id]     # ← corrigé
  vpc_id             = module.network.vpc_id          # ← corrigé

  tags = {
    Project = var.project_name
    Env     = var.env
  }
}

# ================================
# S3 MODULE
# ================================
module "s3" {
  source = "../../modules/S3"

  name = "myproject-prod-bucket"
  tags = {
    Environment = "prod"
    Project     = "MyProject"
  }
}


# ================================
# RDS MODULE
# ================================
module "rds" {
  source = "../../modules/rds"

  name               = "${var.project_name}-rds-${var.env}"
  instance_class     = "db.t3.medium"
  allocated_storage  = 20
  username           = "Myadmin"
  password           = "Admin1234"

  subnet_ids         = module.network.private_subnet_ids
  security_group_ids = [module.network.main_sg_id]     # ← corrigé

  tags = {
    Project = var.project_name
    Env     = var.env
  }
}

# ================================
# EFS MODULE
# ================================
module "efs" {
  source = "../../modules/efs"

  name               = "${var.project_name}-${var.env}-efs"
  security_group_ids = [module.network.main_sg_id]     # ← corrigé
  subnet_ids         = module.network.private_subnet_ids
}

# ================================
# DYNAMODB MODULE
# ================================
module "dynamodb" {
  source     = "../../modules/dynamodb"

  table_name = "${var.project_name}-${var.env}-table"
  hash_key   = "id"
}
