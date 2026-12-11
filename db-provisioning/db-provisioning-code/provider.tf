provider "aws" {
  region = "us-east-2"
}

terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = ">= 6.0.0, < 7.0.0"
    }
  }
}

locals {
  common_tags = {
    Owner   = "DevOps"
    Project = var.project_code
  }
}
