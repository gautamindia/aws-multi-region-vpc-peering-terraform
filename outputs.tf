output "private_vpc_id" {
  value = module.private_vpc.vpc_id
}

output "public_vpc_id" {
  value = module.public_vpc.vpc_id
}

output "private_subnet_id" {
  value = module.private_subnet.subnet_id
}

output "public_subnet_id" {
  value = module.public_subnet.subnet_id
}

output "private_ec2_id" {
  value = module.private_ec2.instance_id
}

output "public_ec2_id" {
  value = module.public_ec2.instance_id
}

output "private_ec2_private_ip" {
  value = module.private_ec2.private_ip
}

output "public_ec2_private_ip" {
  value = module.public_ec2.private_ip
}

output "public_ec2_public_ip" {
  value = module.public_ec2.public_ip
}

output "vpc_peering_connection_id" {
  value = module.vpc_peering.peering_connection_id
}