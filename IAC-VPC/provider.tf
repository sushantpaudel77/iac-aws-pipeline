terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "6.14.0"
    }
  }
  
  backend "s3" {
    bucket = "tf-backend-865accb3"
    key = "dev/terramform.tfstate"
    region = "eu-north-1"
  }
}

provider "aws" {
  # Configuration options
  region = "eu-north-1"
}
