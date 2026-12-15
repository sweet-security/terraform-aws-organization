locals {
  external_id = var.external_id == null || var.external_id == "" ? null : var.external_id
}

variable "org_root_id" {
  description = "Root ID of the AWS Organization (r-...), found in AWS Organizations > AWS accounts > Root. Sweet Security's read-only role is deployed to every account under it."
  type        = string

  validation {
    condition     = can(regex("^r-[0-9a-z]{4,32}$", var.org_root_id))
    error_message = "Must be the organization's root ID (r-...)."
  }
}

variable "sweet_security_organization_role_name" {
  description = "Name of the role Sweet Security assumes in the management account to list the organization's accounts."
  type        = string
  default     = "sweet-security-organization-role"
}

variable "sweet_security_role_name" {
  description = "Name of the read-only role created in every account for Sweet Security's cloud visibility."
  type        = string
  default     = "sweet-security-read-only"
}

variable "ssm_parameter_name" {
  description = "Name of the SSM parameter holding the per-account role name."
  type        = string
  default     = "sweet-security-role-name"

  validation {
    condition     = can(regex("^([\\w.-]+|(/[\\w.-]+){1,15})$", var.ssm_parameter_name)) && !can(regex("^/?(?i:aws|ssm)", var.ssm_parameter_name))
    error_message = "Must be letters, digits or _.-, or a path of up to 15 such levels that starts with / (e.g. /sweet/role-name), and can't start with aws or ssm."
  }
}

variable "stack_set_name" {
  description = "Name of the StackSet that creates the read-only role in every account but the management account."
  type        = string
  default     = "sweet-security-stack-set-role-creator"

  validation {
    condition     = can(regex("^[a-zA-Z][a-zA-Z0-9-]{0,127}$", var.stack_set_name))
    error_message = "A StackSet name is 1 to 128 letters, digits or hyphens, and starts with a letter."
  }
}

variable "external_id" {
  description = "Optional. The external ID Sweet Security presents when it assumes the roles. Enter the same value in Sweet. Empty string is treated as unset."
  type        = string
  default     = null

  validation {
    condition     = var.external_id == null || var.external_id == "" || (can(regex("^[\\w+=,.@:/-]{2,}$", var.external_id)) && try(length(var.external_id) <= 1224, false))
    error_message = "The external ID must be 2 to 1224 letters, digits or _+=,.@:/- (no spaces), or empty."
  }
}
