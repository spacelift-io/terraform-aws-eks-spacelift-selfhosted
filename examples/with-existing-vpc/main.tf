locals {
  # Defined up front, because the subnet tags carry the cluster name.
  cluster_name = "spacelift-cluster"
}

module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "spacelift-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["eu-north-1a", "eu-north-1b", "eu-north-1c"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24", "10.0.3.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.103.0/24"]

  enable_nat_gateway = true

  enable_dns_hostnames = true
  enable_dns_support   = true

  private_subnet_tags = {
    "kubernetes.io/cluster/${local.cluster_name}" = "shared"
    "kubernetes.io/role/internal-elb"             = "1"
  }

  public_subnet_tags = {
    "kubernetes.io/cluster/${local.cluster_name}" = "shared"
    "kubernetes.io/role/elb"                      = "1"
  }
}

# The module adds the rule that lets the cluster nodes reach the database.
resource "aws_security_group" "database" {
  name        = "spacelift-database"
  description = "The security group defining what services can access the Spacelift database"
  vpc_id      = module.vpc.vpc_id
}

module "spacelift_eks_selfhosted" {
  source = "../../"

  aws_region         = "eu-north-1"
  server_domain      = "spacelift.example.com"
  rds_engine_version = "18.6"

  create_vpc         = false
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets
  public_subnet_ids  = module.vpc.public_subnets

  rds_security_group_ids = [aws_security_group.database.id]

  eks_cluster_name = local.cluster_name
}
