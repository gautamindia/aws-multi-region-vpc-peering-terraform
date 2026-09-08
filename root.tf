locals {
  name_prefix = "${var.project_name}-${var.environment}"

  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}




module "private_vpc" {
  source = "./modules/vpc"

  providers = {
    aws = aws.priv
  }

  vpc_cidr    = var.private_vpc_cidr
  name_prefix = "${local.name_prefix}-private"
  tags        = local.common_tags
}




module "public_vpc" {
  source = "./modules/vpc"

  providers = {
    aws = aws.pub
  }

  vpc_cidr    = var.public_vpc_cidr
  name_prefix = "${local.name_prefix}-public"
  tags        = local.common_tags
}




module "private_subnet" {
  source = "./modules/subnet"

  providers = {
    aws = aws.priv
  }

  vpc_id            = module.private_vpc.vpc_id
  cidr_block        = var.private_subnet_cidr
  availability_zone = var.private_availability_zone
  public_subnet     = false

  name_prefix = "${local.name_prefix}-private"
  tags        = local.common_tags
}




module "public_subnet" {
  source = "./modules/subnet"

  providers = {
    aws = aws.pub
  }

  vpc_id            = module.public_vpc.vpc_id
  cidr_block        = var.public_subnet_cidr
  availability_zone = var.public_availability_zone
  public_subnet     = true

  name_prefix = "${local.name_prefix}-public"
  tags        = local.common_tags
}




module "public_igw" {
  source = "./modules/internet-gateway"

  providers = {
    aws = aws.pub
  }

  vpc_id = module.public_vpc.vpc_id

  name_prefix = "${local.name_prefix}-public"
  tags        = local.common_tags
}




module "private_route_table" {
  source = "./modules/route-table"

  providers = {
    aws = aws.priv
  }

  vpc_id    = module.private_vpc.vpc_id
  subnet_id = module.private_subnet.subnet_id

  internet_gateway_id   = null
  create_internet_route = false

  name_prefix = "${local.name_prefix}-private"
  tags        = local.common_tags
}




module "public_route_table" {
  source = "./modules/route-table"

  providers = {
    aws = aws.pub
  }

  vpc_id                = module.public_vpc.vpc_id
  subnet_id             = module.public_subnet.subnet_id
  create_internet_route = true

  internet_gateway_id = module.public_igw.igw_id

  name_prefix = "${local.name_prefix}-public"
  tags        = local.common_tags
}




module "private_security_group" {
  source = "./modules/security-group"

  providers = {
    aws = aws.priv
  }

  vpc_id = module.private_vpc.vpc_id

  ssh_cidr  = var.ssh_cidr
  http_cidr = var.http_cidr
  ping_cidr = var.public_vpc_cidr

  name_prefix = "${local.name_prefix}-private"
  tags        = local.common_tags
}




module "public_security_group" {
  source = "./modules/security-group"

  providers = {
    aws = aws.pub
  }

  vpc_id = module.public_vpc.vpc_id

  ssh_cidr  = var.ssh_cidr
  http_cidr = var.http_cidr
  ping_cidr = var.private_vpc_cidr

  name_prefix = "${local.name_prefix}-public"
  tags        = local.common_tags
}




module "private_ec2" {
  source = "./modules/ec2"

  providers = {
    aws = aws.priv
  }

  ami_id        = var.private_ami_id
  instance_type = var.instance_type

  subnet_id         = module.private_subnet.subnet_id
  security_group_id = module.private_security_group.security_group_id

  key_name = var.private_key_name

  associate_public_ip_address = false

  name_prefix = "${local.name_prefix}-private"
  tags        = local.common_tags
}




module "public_ec2" {
  source = "./modules/ec2"

  providers = {
    aws = aws.pub
  }

  ami_id        = var.public_ami_id
  instance_type = var.instance_type

  subnet_id         = module.public_subnet.subnet_id
  security_group_id = module.public_security_group.security_group_id

  key_name = var.public_key_name

  associate_public_ip_address = true

  name_prefix = "${local.name_prefix}-public"
  tags        = local.common_tags
}




module "vpc_peering" {
  source = "./modules/vpc-peering"

  providers = {
    aws.requester = aws.priv
    aws.accepter  = aws.pub
  }

  requester_vpc_id = module.private_vpc.vpc_id
  accepter_vpc_id  = module.public_vpc.vpc_id

  requester_route_table_id = module.private_route_table.route_table_id
  accepter_route_table_id  = module.public_route_table.route_table_id

  requester_vpc_cidr = var.private_vpc_cidr
  accepter_vpc_cidr  = var.public_vpc_cidr

  accepter_region = var.public_region

  name_prefix = local.name_prefix
  tags        = local.common_tags
}