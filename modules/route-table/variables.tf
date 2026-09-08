variable "vpc_id" {
  type = string
}

variable "subnet_id" {
  type = string
}

variable "internet_gateway_id" {
  type    = string
  default = null
}

variable "create_internet_route" {
  type    = bool
  default = false
}

variable "name_prefix" {
  type = string
}

variable "tags" {
  type = map(string)
}