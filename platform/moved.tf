moved {
  from = module.jenkins_roles_anywhere.aws_iam_role.this
  to   = module.jenkins_roles_anywhere.aws_iam_role.this["deployer"]
}

moved {
  from = module.jenkins_roles_anywhere.aws_iam_role_policy_attachment.this["arn:aws:iam::aws:policy/AdministratorAccess"]
  to   = module.jenkins_roles_anywhere.aws_iam_role_policy_attachment.this["deployer|admin"]
}

moved {
  from = module.jenkins_roles_anywhere.aws_rolesanywhere_profile.this
  to   = module.jenkins_roles_anywhere.aws_rolesanywhere_profile.this["deployer"]
}