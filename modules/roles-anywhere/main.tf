resource "aws_rolesanywhere_trust_anchor" "this" {
  name    = var.trust_anchor_name
  enabled = true
  tags    = var.tags

  source {
    source_type = "CERTIFICATE_BUNDLE"
    source_data {
      x509_certificate_data = var.ca_certificate_pem
    }
  }
}

locals {
  role_policy_attachments = merge([
    for role_key, role in var.roles : {
      for policy_key, policy_arn in role.policy_arns :
      "${role_key}|${policy_key}" => {
        role_key   = role_key
        policy_arn = policy_arn
      }
    }
  ]...)
}

data "aws_iam_policy_document" "trust" {
  for_each = var.roles

  statement {
    actions = [
      "sts:AssumeRole",
      "sts:TagSession",
      "sts:SetSourceIdentity",
    ]

    principals {
      type        = "Service"
      identifiers = ["rolesanywhere.amazonaws.com"]
    }

    condition {
      test     = "ArnEquals"
      variable = "aws:SourceArn"
      values   = [aws_rolesanywhere_trust_anchor.this.arn]
    }

    condition {
      test     = "StringEquals"
      variable = "aws:PrincipalTag/x509Subject/CN"
      values   = [each.value.allowed_certificate_cn]
    }
  }
}

resource "aws_iam_role" "this" {
  for_each = var.roles

  name                 = each.value.role_name
  assume_role_policy   = data.aws_iam_policy_document.trust[each.key].json
  max_session_duration = 3600
  tags                 = var.tags
}

resource "aws_iam_role_policy_attachment" "this" {
  for_each = local.role_policy_attachments

  role       = aws_iam_role.this[each.value.role_key].name
  policy_arn = each.value.policy_arn
}

resource "aws_rolesanywhere_profile" "this" {
  for_each = var.roles

  name             = each.value.profile_name
  enabled          = true
  role_arns        = [aws_iam_role.this[each.key].arn]
  duration_seconds = each.value.session_duration_seconds
  tags             = var.tags
}