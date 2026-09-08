variable "ami_id" {
  type = string
}

variable "instance_type" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "security_group_id" {
  type = string
}

variable "key_name" {
  type = string
}
variable "tags" {
  type = map(string)

}
variable "name_prefix" {
  type = string

}
variable "associate_public_ip_address" {
  type = bool
}
