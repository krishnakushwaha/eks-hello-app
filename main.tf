# AWS Provider Configuration
provider "aws" {
  region = var.aws_region
}

# Data source for availability zones in the region
data "aws_availability_zones" "available" {
  state = "available"
}

# VPC Configuration
module "vpc" {
  source = "./modules/vpc"

  vpc_name        = var.vpc_name
  vpc_cidr        = var.vpc_cidr
  azs             = slice(data.aws_availability_zones.available.names, 0, 3)
  private_subnets = var.private_subnets
  public_subnets  = var.public_subnets

  enable_nat_gateway = true
  single_nat_gateway = true

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}

# EKS Cluster Configuration
module "eks" {
  source = "./modules/eks"

  cluster_name    = var.cluster_name
  vpc_id         = module.vpc.vpc_id
  subnet_ids     = module.vpc.private_subnets
  instance_types = var.node_instance_types
  desired_size   = var.desired_nodes
  min_size       = var.min_nodes
  max_size       = var.max_nodes

  tags = {
    Environment = var.environment
    Project     = var.project_name
  }
}
