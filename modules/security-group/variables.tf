variable "vpc_id" {
  type = string
}

variable "ssh_cidr" {
  type = string
}

variable "http_cidr" {
  type = string
}

variable "ping_cidr" {
  type = string
}

variable "name_prefix" {
  type = string
}

variable "tags" {
  type = map(string)
}