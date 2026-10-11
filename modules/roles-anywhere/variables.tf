variable "trust_anchor_name" {
  description = "Name of the Roles Anywhere trust anchor."
  type        = string
}

variable "ca_certificate_pem" {
  description = "PEM-encoded public certificate of the CA that issues client certificates."
  type        = string
}

variable "roles" {
  description = "Roles that certificate holders can assume, keyed by a short identifier. policy_arns is a map with static keys so values can be unknown until apply."
  type = map(object({
    role_name                = string
    profile_name             = string
    allowed_certificate_cn   = string
    policy_arns              = map(string)
    session_duration_seconds = optional(number, 3600)
  }))
}

variable "tags" {
  description = "Extra tags applied to supported resources."
  type        = map(string)
  default     = {}
}