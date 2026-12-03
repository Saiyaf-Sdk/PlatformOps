terraform {
  required_version = ">= 1.10.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = "ap-southeast-2"

  allowed_account_ids = ["962465354377"]

  default_tags {
    tags = {
      Project     = "PlatformOps"
      Environment = "Development"
      ManagedBy   = "Terraform"
    }
  }
}
