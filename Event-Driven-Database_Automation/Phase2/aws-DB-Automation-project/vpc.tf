module "vpc" {
  source = "terraform-aws-modules/vpc/aws"
  version = "6.7.3"
  name = var.VPC_NAME
  cidr = var.VpcCIDR
  azs             = [var.Zone1]
  private_subnets = [var.PrivSub1CIDR]
  public_subnets  = [var.PubSub1CIDR]
  enable_nat_gateway   = true
  single_nat_gateway   = true
  enable_dns_hostnames = true
  enable_dns_support   = true
  manage_default_network_acl = false
  map_public_ip_on_launch = true
  tags = {
    Terraform   = "true"
    Environment = "Prod"
  }

  vpc_tags = {
    Name = var.VPC_NAME
  }
}