terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  alias  = "priv"
  region = var.private_region
}

provider "aws" {
  alias  = "pub"
  region = var.public_region
}