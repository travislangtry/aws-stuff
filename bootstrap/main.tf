terraform {
  required_version = "~> 1.16"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

variable "region" {
  type    = string
  default = "us-east-1"
}

provider "aws" {
  region = var.region
  default_tags {
    tags = {
      Project   = "solutions-architect-associate"
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

locals {
  bucket_name = "tfstate-${data.aws_caller_identity.current.account_id}-${var.region}"
}

module "state_bucket" {
  source      = "../modules/state-bucket"
  bucket_name = local.bucket_name
}

output "state_bucket" {
  value = module.state_bucket.bucket_id
}