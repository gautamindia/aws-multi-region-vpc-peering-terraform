resource "aws_subnet" "main" {
  vpc_id                  = var.vpc_id
  cidr_block              = var.cidr_block
  map_public_ip_on_launch = var.public_subnet
  availability_zone       = var.availability_zone

  tags = merge(var.tags, {
    Name = "${var.name_prefix}-subnet"
  })
}