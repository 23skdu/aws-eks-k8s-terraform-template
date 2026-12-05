##############################################################################
# modules/kms/variables.tf
##############################################################################

variable "cluster_name" {
  description = "Name of the EKS cluster."
  type        = string
}

variable "deletion_window_in_days" {
  description = "Number of days before the KMS key is deleted after scheduling deletion."
  type        = number
  default     = 7

  validation {
    condition     = var.deletion_window_in_days >= 7 && var.deletion_window_in_days <= 30
    error_message = "deletion_window_in_days must be between 7 and 30."
  }
}

variable "rotation_period_in_days" {
  description = "Rotation period for the KMS key in days. AWS KMS supports 90-2560 days."
  type        = number
  default     = 90

  validation {
    condition     = var.rotation_period_in_days >= 90 && var.rotation_period_in_days <= 2560
    error_message = "rotation_period_in_days must be between 90 and 2560."
  }
}

variable "key_spec" {
  description = "Key spec for the CMK. Use SYMMETRIC_DEFAULT for envelope-encryption KEK."
  type        = string
  default     = "SYMMETRIC_DEFAULT"

  validation {
    condition     = var.key_spec == "SYMMETRIC_DEFAULT"
    error_message = "key_spec must be SYMMETRIC_DEFAULT for this template."
  }
}

variable "key_usage" {
  description = "Key usage for the CMK."
  type        = string
  default     = "ENCRYPT_DECRYPT"

  validation {
    condition     = var.key_usage == "ENCRYPT_DECRYPT"
    error_message = "key_usage must be ENCRYPT_DECRYPT."
  }
}

variable "tags" {
  description = "Map of tags to apply to all resources."
  type        = map(string)
  default     = {}
}
