# -----------------------------
# Terraform Configuration
# Provider and Backend Setup
# -----------------------------

terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Partial backend config: bucket is passed at init time
  #   terraform init -backend-config="bucket=<state-bucket>"
  backend "s3" {
    key          = "production/terraform.tfstate"
    region       = "ap-southeast-1"
    encrypt      = true
    use_lockfile = true
  }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      Repository  = "github.com/luannguyen-boop/devsecops-ecs-demo"
    }
  }
}
