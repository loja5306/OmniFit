terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 5.0"
    }
  }

  backend "s3" {
    bucket       = "omnifit-terraform-state"
    key          = "omnifit/terraform.tfstate"
    region       = "eu-west-2"
    profile      = "terraform"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region  = var.aws_region
  profile = "terraform"
}

provider "aws" {
  alias   = "us_east_1"
  region  = "us-east-1"
  profile = "terraform"
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

module "network" {
  source     = "./modules/network"
  aws_region = var.aws_region
  name       = "omnifit"
}

module "frontend" {
  source          = "./modules/frontend"
  frontend_domain = var.frontend_domain
  name            = "omnifit"
  providers = {
    aws           = aws
    aws.us_east_1 = aws.us_east_1
  }
}

module "database" {
  source      = "./modules/database"
  subnet_ids  = module.network.private_subnet_ids
  vpc_id      = module.network.vpc_id
  name        = "omnifit"
  db_user     = var.db_user
  db_password = var.db_password
}

module "backend" {
  source             = "./modules/backend"
  name               = "omnifit"
  db_user            = var.db_user
  db_password        = var.db_password
  jwt_key            = var.jwt_key
  frontend_url       = "https://${var.frontend_domain}"
  vpc_id             = module.network.vpc_id
  db_sg_id           = module.database.security_group_id
  db_host            = module.database.endpoint
  db_port            = module.database.port
  aws_region         = var.aws_region
  public_subnet_id   = module.network.public_subnet_id
  private_subnet_ids = module.network.private_subnet_ids
  api_domain         = var.api_domain
}

module "cost_management" {
  source        = "./modules/cost_management"
  name          = "omnifit"
  monthly_limit = 10
  alert_email   = "lukeatkinson0601@gmail.com"
}

module "cicd" {
  source                                          = "./modules/cicd"
  name                                            = "omnifit"
  github_user                                     = "loja5306"
  github_repo                                     = "OmniFit"
  ecr_repository_arn                              = module.backend.ecr_repository_arn
  ecs_cluster_arn                                 = module.backend.ecs_cluster_arn
  ecs_service_arn                                 = module.backend.ecs_service_arn
  ecs_execution_role_arn                          = module.backend.ecs_execution_role_arn
  migrations_task_definition_arn_without_revision = module.backend.migrations_task_definition_arn_without_revision
  frontend_bucket_arn                             = module.frontend.frontend_bucket_arn
  cloudfront_distribution_arn                     = module.frontend.cloudfront_distribution_arn
}