output "iam_role_arn" {
  description = "ARN of the role Sweet Security assumes to list the organization's accounts."
  value       = aws_iam_role.sweet_organization.arn
}

output "ssm_parameter_arn" {
  description = "ARN of the SSM parameter holding the per-account role name."
  value       = aws_ssm_parameter.sweet_security_role_name.arn
}

output "external_id" {
  description = "The external ID Sweet Security presents when it assumes the roles. Null if not configured."
  value       = local.external_id
}
