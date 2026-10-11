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
      Project   = "aws-infra"
      ManagedBy = "terraform"
    }
  }
}

data "aws_caller_identity" "current" {}

locals {
  state_bucket = "tfstate-${data.aws_caller_identity.current.account_id}-${var.region}"
}

# Explicit read access to Terraform state, so the plan role keeps working
# even if you later swap ReadOnlyAccess for something narrower.
data "aws_iam_policy_document" "plan_state_read" {
  statement {
    sid       = "ListStateBucket"
    actions   = ["s3:ListBucket"]
    resources = ["arn:aws:s3:::${local.state_bucket}"]
  }
  statement {
    sid       = "ReadState"
    actions   = ["s3:GetObject"]
    resources = ["arn:aws:s3:::${local.state_bucket}/*"]
  }
}

resource "aws_iam_policy" "plan_state_read" {
  name   = "terraform-plan-state-read"
  policy = data.aws_iam_policy_document.plan_state_read.json
}

module "jenkins_roles_anywhere" {
  source = "../modules/roles-anywhere"

  trust_anchor_name  = "homelab-ca"
  ca_certificate_pem = file("${path.module}/homelab-ca.crt")

  roles = {
    deployer = {
      role_name              = "jenkins-terraform-deployer"
      profile_name           = "jenkins"
      allowed_certificate_cn = "jenkins-terraform"
      policy_arns = {
        admin = "arn:aws:iam::aws:policy/AdministratorAccess"
      }
    }

    planner = {
      role_name              = "jenkins-terraform-planner"
      profile_name           = "jenkins-plan"
      allowed_certificate_cn = "jenkins-terraform-plan"
      policy_arns = {
        read_only  = "arn:aws:iam::aws:policy/ReadOnlyAccess"
        state_read = aws_iam_policy.plan_state_read.arn
      }
    }
  }
}

output "trust_anchor_arn" {
  value = module.jenkins_roles_anywhere.trust_anchor_arn
}

output "role_arns" {
  value = module.jenkins_roles_anywhere.role_arns
}

output "profile_arns" {
  value = module.jenkins_roles_anywhere.profile_arns
}