output "trust_anchor_arn" {
  value = aws_rolesanywhere_trust_anchor.this.arn
}

output "role_arns" {
  value = { for key, role in aws_iam_role.this : key => role.arn }
}

output "profile_arns" {
  value = { for key, profile in aws_rolesanywhere_profile.this : key => profile.arn }
}