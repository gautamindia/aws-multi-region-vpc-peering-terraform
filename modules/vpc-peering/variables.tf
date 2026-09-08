variable "requester_vpc_id" {
  type = string
}

variable "accepter_vpc_id" {
  type = string
}

variable "requester_route_table_id" {
  type = string
}

variable "accepter_route_table_id" {
  type = string
}

variable "requester_vpc_cidr" {
  type = string
}

variable "accepter_vpc_cidr" {
  type = string
}

variable "accepter_region" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "tags" {
  type = map(string)
}