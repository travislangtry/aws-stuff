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

module "jenkins_roles_anywhere" {
  source = "../modules/roles-anywhere"

  trust_anchor_name      = "homelab-ca"
  ca_certificate_pem     = file("${path.module}/homelab-ca.crt")
  role_name              = "jenkins-terraform-deployer"
  profile_name           = "jenkins"
  allowed_certificate_cn = "jenkins-terraform"

  # Placeholder while you're learning. This role's permissions are your blast
  # radius, so replace this with a scoped policy once you know what you need.
  policy_arns = ["arn:aws:iam::aws:policy/AdministratorAccess"]
}

output "trust_anchor_arn" {
  value = module.jenkins_roles_anywhere.trust_anchor_arn
}

output "profile_arn" {
  value = module.jenkins_roles_anywhere.profile_arn
}

output "role_arn" {
  value = module.jenkins_roles_anywhere.role_arn
}