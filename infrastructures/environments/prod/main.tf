# environments/prod/main.tf

terraform {
  required_version = "~> 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # The bucket name is passed in with -backend-config
  backend "s3" {
    key    = "monorepo-cicd/prod/terraform.tfstate"
    region = "us-east-1"
  }
}

provider "aws" {
  region = "us-east-1"
}

locals {
  name = "monorepo-prod"
}

module "vpc" {
  source          = "../../modules/vpc"
  name            = local.name
  vpc_cidr        = "10.1.0.0/16"
  public_subnets  = ["10.1.1.0/24", "10.1.2.0/24"]
  private_subnets = ["10.1.101.0/24", "10.1.102.0/24"]
}

module "iam" {
  source = "../../modules/iam"
  name   = local.name
}

module "ecr" {
  source = "../../modules/ecr"
  name   = local.name
}

module "security" {
  source = "../../modules/security"
  name   = local.name
  vpc_id = module.vpc.vpc_id
}

module "alb" {
  source            = "../../modules/alb"
  name              = local.name
  vpc_id            = module.vpc.vpc_id
  public_subnets    = module.vpc.public_subnets
  security_group_id = module.security.alb_sg_id
}

module "ecs" {
  source                = "../../modules/ecs"
  name                  = local.name
  private_subnets       = module.vpc.private_subnets
  ecs_task_role_arn     = module.iam.ecs_task_role_arn
  ecs_security_group_id = module.security.ecs_sg_id
  target_group_arn      = module.alb.target_group_arn
}

module "codedeploy" {
  source             = "../../modules/codedeploy"
  name               = local.name
  ecs_service_name   = module.ecs.service_name
  ecs_cluster_name   = module.ecs.cluster_name
  listener_arn       = module.alb.listener_arn
  target_group_names = module.alb.target_group_names
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "alb_dns" {
  value = module.alb.dns_name
}
