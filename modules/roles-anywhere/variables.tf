variable "trust_anchor_name" {
  description = "Name of the Roles Anywhere trust anchor."
  type        = string
}

variable "ca_certificate_pem" {
  description = "PEM-encoded public certificate of the CA that issues client certificates."
  type        = string
}

variable "role_name" {
  description = "Name of the IAM role that certificate holders can assume."
  type        = string
}

variable "profile_name" {
  description = "Name of the Roles Anywhere profile."
  type        = string
}

variable "allowed_certificate_cn" {
  description = "Only client certificates with this subject common name can assume the role."
  type        = string
}

variable "policy_arns" {
  description = "ARNs of IAM policies to attach to the role."
  type        = set(string)
}

variable "session_duration_seconds" {
  description = "Lifetime of the temporary credentials (900-3600)."
  type        = number
  default     = 3600

  validation {
    condition     = var.session_duration_seconds >= 900 && var.session_duration_seconds <= 3600
    error_message = "Roles Anywhere sessions must be between 900 and 3600 seconds."
  }
}

variable "tags" {
  description = "Extra tags applied to supported resources."
  type        = map(string)
  default     = {}
}