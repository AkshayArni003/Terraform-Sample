terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.18.0"
    }
    archive = {
      source = "hashicorp/archive"
      version = "2.7.1"
    }
  }
  backend "s3" {
    bucket = "ada-automation-testing-tfstate-stg-na"
    key = "authentication-manager/terraform.tfstate"
    region = "us-east-2"
    encrypt = true
  }
}

provider "aws" {
  region = var.aws_region
}

module "authentication_manager" {
    source = "../../modules/authentication-manager"
    function_name = var.function_name
    user_pool_id = var.user_pool_id
    region = var.aws_region
    client_id = var.client_id
}

