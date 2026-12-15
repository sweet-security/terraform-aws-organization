locals {
  sweet_assume_role_policy = {
    Version = "2012-10-17"
    Statement = [merge(
      {
        Effect    = "Allow"
        Principal = { AWS = "arn:aws:iam::151919280050:role/sweet" }
        Action    = "sts:AssumeRole"
      },
      local.external_id == null ? {} : { Condition = { StringEquals = { "sts:ExternalId" = local.external_id } } }
    )]
  }

  sweet_org_readonly_policy = {
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "organizations:DescribeOrganization",
          "organizations:ListAccounts",
          "organizations:ListRoots",
          "organizations:ListOrganizationalUnitsForParent",
          "organizations:ListAccountsForParent",
          "organizations:ListParents",
          "organizations:ListTagsForResource",
          "ec2:DescribeRegions"
        ]
        Resource = "*"
      },
      {
        Effect   = "Allow"
        Action   = "ssm:GetParameter"
        Resource = aws_ssm_parameter.sweet_security_role_name.arn
      }
    ]
  }

  readonly_access_policy_arn = "arn:aws:iam::aws:policy/ReadOnlyAccess"
}

resource "aws_ssm_parameter" "sweet_security_role_name" {
  name        = var.ssm_parameter_name
  description = "A name for the role that will be created in every account which Sweet Security will use for cloud visibility"
  type        = "String"
  value       = var.sweet_security_role_name
}

resource "aws_iam_role" "sweet_organization" {
  name               = var.sweet_security_organization_role_name
  description        = "This role will be assumed by Sweet Security for listing all accounts under organization"
  assume_role_policy = jsonencode(local.sweet_assume_role_policy)
}

resource "aws_iam_role_policy" "sweet_organization_account_lister" {
  name   = "sweet-security-organization-account-lister"
  role   = aws_iam_role.sweet_organization.name
  policy = jsonencode(local.sweet_org_readonly_policy)
}

resource "aws_cloudformation_stack_set" "sweet" {
  name             = var.stack_set_name
  description      = "StackSet to create Sweet Security's roles across accounts in your organization"
  permission_model = "SERVICE_MANAGED"
  capabilities     = ["CAPABILITY_NAMED_IAM"]

  auto_deployment {
    enabled                          = true
    retain_stacks_on_account_removal = false
  }

  parameters = {
    SweetSecurityRoleName = var.sweet_security_role_name
  }

  template_body = jsonencode({
    AWSTemplateFormatVersion = "2010-09-09"
    Parameters = {
      SweetSecurityRoleName = { Type = "String" }
    }
    Resources = {
      sweetsecurity = {
        Type = "AWS::IAM::Role"
        Properties = {
          RoleName                 = { Ref = "SweetSecurityRoleName" }
          Description              = "This role will be assumed by Sweet Security for providing full cloud visibility"
          AssumeRolePolicyDocument = local.sweet_assume_role_policy
          ManagedPolicyArns        = [local.readonly_access_policy_arn]
        }
      }
    }
  })
}

resource "aws_cloudformation_stack_set_instance" "sweet" {
  stack_set_name = aws_cloudformation_stack_set.sweet.name

  deployment_targets {
    organizational_unit_ids = [var.org_root_id]
  }
}

resource "aws_iam_role" "sweet_security" {
  name               = var.sweet_security_role_name
  description        = "This role will be assumed by Sweet Security for providing full cloud visibility"
  assume_role_policy = jsonencode(local.sweet_assume_role_policy)
}

resource "aws_iam_role_policy_attachment" "sweet_security_readonly_access" {
  role       = aws_iam_role.sweet_security.name
  policy_arn = local.readonly_access_policy_arn
}
