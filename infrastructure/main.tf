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