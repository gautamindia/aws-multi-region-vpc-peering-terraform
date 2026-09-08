variable "vpc_cidr" {
  type = string
}

variable "tags" {
  type = map(string)

}

variable "name_prefix" {
  type        = string
  description = "Prefix used for naming resources"
}