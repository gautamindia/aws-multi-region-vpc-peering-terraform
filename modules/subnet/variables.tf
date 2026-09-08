variable "tags" {
  type = map(string)

}

variable "name_prefix" {
  type        = string
  description = "Prefix used for naming resources"
}

variable "vpc_id" {
  type = string

}
variable "availability_zone" {
  type = string
}
variable "cidr_block" {
  type = string

}
variable "public_subnet" {
  type = bool

}