terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = var.region
}

module "network" {
  source               = "../../modules/network"
  vpc_id           = var.vpc_id
  region               = var.region
  vpc_cidr             = var.vpc_cidr
  public_subnet_cidrs  = var.public_subnet_cidr
  private_subnet_cidrs = var.private_subnet_cidrs
  availability_zones   = var.availability_zones
  allowed_ssh_cidr     = var.allowed_ssh_cidr
  project_name         = var.project_name
  env                  = var.env
  tags = {
    project = var.project_name
    env     = var.env
  }
}

module "compute" {
  source = "../../modules/compute"

  subnet_id              = module.network.public_subnet_ids[0]
  ami                    = var.ami
  instance_type          = var.instance_type
  vpc_security_group_ids = [module.network.main_sg_id]
  instance_count         = var.instance_count
  vpc_id                 = module.network.vpc_id

  project_name = var.project_name
  env          = var.env

  tags = {
    project = var.project_name
    env     = var.env
  }
}

module "s3" {
  source      = "../../modules/s3"
  bucket_name = "nourchaine-dev-bucket"
}

module "efs" {
  source             = "../../modules/efs"
  name               = "dev-efs"
  subnet_ids         = module.network.private_subnet_ids
  security_group_ids = [module.network.main_sg_id]
  tags = {
    env     = var.env
    project = var.project_name
  }
}

module "rds" {
  source             = "../../modules/rds"
  name               = "dev-rds"
  subnet_ids         = module.network.private_subnet_ids
  security_group_ids = [module.network.main_sg_id]
  instance_class     = "db.t3.micro"
  allocated_storage  = 20
  username           = "dbadmin"
  password           = "Password123"
  tags = {
    project = var.project_name
    env     = var.env
  }
}

module "dynamodb" {
  source       = "../../modules/dynamodb"
  table_name   = "dev-dynamodb"
  hash_key     = "ID"
  billing_mode = "PAY_PER_REQUEST"
  tags = {
    project = var.project_name
    env     = var.env
  }
}

module "load_balancer" {
  source             = "../../modules/load_balancer"
  name               = "dev-alb"
  subnet_ids         = module.network.public_subnet_ids
  security_group_ids = [module.network.main_sg_id]
  vpc_id             = module.network.vpc_id

  tags = {
    project = var.project_name
    env     = var.env
  }
}

resource "aws_lb_target_group_attachment" "compute" {
  count = length(module.compute.instance_ids)

  target_group_arn = module.load_balancer.target_group_arn
  target_id        = module.compute.instance_ids[count.index]
  port             = 80
}
