data "aws_caller_identity" "current" {}

data "aws_availability_zones" "available" {
  state = "available"
}

locals {
  name = "mochacloud-dev"
  azs  = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "vpc" {
  source = "../../core/vpc"

  name                 = local.name
  cidr_block           = "10.0.0.0/16"
  azs                  = local.azs
  public_subnet_cidrs  = ["10.0.0.0/24", "10.0.1.0/24"]
  private_subnet_cidrs = ["10.0.10.0/24", "10.0.11.0/24"]
  enable_nat_gateway   = false
}

module "artifacts_bucket" {
  source = "../../core/s3-bucket"

  # Account ID keeps the name globally unique.
  name          = "${local.name}-artifacts-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}
