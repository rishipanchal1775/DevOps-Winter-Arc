terraform {
  required_version = ">= 1.9.0, < 2.0.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Example remote backend configuration.
  # Replace the bucket with an existing, secured S3 bucket
  # before running terraform init.
  backend "s3" {
    bucket       = "REPLACE-WITH-YOUR-TERRAFORM-STATE-BUCKET"
    key          = "day78/network/terraform.tfstate"
    region       = "ap-south-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = "ap-south-1"
}

variable "vpc_id" {
  description = "ID of the VPC in which private subnets will be created."
  type        = string

  validation {
    condition     = can(regex("^vpc-[0-9a-f]+$", var.vpc_id))
    error_message = "Provide a valid VPC ID, for example vpc-0123456789abcdef0."
  }
}

variable "subnets" {
  description = "Unique IPv4 CIDR blocks for the private subnets."
  type        = set(string)

  default = [
    "10.0.1.0/24",
    "10.0.2.0/24",
    "10.0.3.0/24"
  ]

  validation {
    condition = alltrue([
      for cidr in var.subnets : can(cidrhost(cidr, 0))
    ])
    error_message = "Every subnet entry must be a valid IPv4 CIDR block."
  }
}

resource "aws_subnet" "private" {
  for_each = var.subnets

  vpc_id                  = var.vpc_id
  cidr_block              = each.value
  map_public_ip_on_launch = false

  tags = {
    Name        = "private-${replace(each.value, "/", "-")}"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
