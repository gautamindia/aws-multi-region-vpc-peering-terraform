project_name = "aws-infrastructure"
environment  = "dev"

private_region = "us-east-1"
public_region  = "ap-south-1"

private_vpc_cidr = "10.1.0.0/16"
public_vpc_cidr  = "10.0.0.0/16"

private_subnet_cidr = "10.1.1.0/24"
public_subnet_cidr  = "10.0.1.0/24"

private_availability_zone = "us-east-1a"
public_availability_zone  = "ap-south-1a"

private_ami_id = "ami-0b6d9d3d33ba97d99"
public_ami_id  = "ami-01a00762f46d584a1"

instance_type = "t3.micro"

private_key_name = "ssh-key"
public_key_name  = "ssh-key"

ssh_cidr  = "0.0.0.0/0"
http_cidr = "0.0.0.0/0"