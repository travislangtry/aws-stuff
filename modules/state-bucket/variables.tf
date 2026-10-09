variable "bucket_name" {
  description = "Globally unique name for the Terraform state bucket."
  type        = string
}

variable "noncurrent_version_retention_days" {
  description = "Days to keep old state versions before expiring them."
  type        = number
  default     = 90
}

variable "tags" {
  description = "Extra tags applied to the bucket."
  type        = map(string)
  default     = {}
}