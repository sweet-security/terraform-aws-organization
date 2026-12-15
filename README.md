# terraform-aws-organization

Terraform module for connecting an AWS Organization to Sweet Security. Apply it
in the organization's management account. Every account under the organization
root gets the IAM role Sweet assumes to read it, with the AWS `ReadOnlyAccess`
managed policy attached.

Resources created:

- SSM parameter holding the name of the read-only role.
- IAM role Sweet assumes in the management account to list the organization's
  accounts, with an inline policy for the Organizations list and describe
  actions, `ec2:DescribeRegions` and `ssm:GetParameter` on the SSM parameter.
- Service-managed CloudFormation StackSet, with auto-deployment, that creates
  the read-only role in every account under the root, including accounts added
  later.
- The same read-only role in the management account, which a service-managed
  StackSet doesn't deploy to.

Every role trusts Sweet's account, optionally conditioned on `sts:ExternalId`.

## Usage

```hcl
module "sweet" {
  source  = "sweet-security/organization/aws"
  version = "~> 1.0"

  org_root_id = "r-xxxx"

  # optional
  external_id = "your-external-id"
}
```

## Requirements

- Terraform with the `aws` provider configured for the organization's management
  account, in the region where the SSM parameter and StackSet should be created.
- AWS Organizations with all features enabled, and trusted access for
  CloudFormation StackSets activated (CloudFormation console > StackSets, or
  `aws cloudformation activate-organizations-access`).
- Permissions to create IAM roles and policies, SSM parameters and
  CloudFormation StackSets in the management account.

StackSet and SSM parameter names are unique per account and region, and role
names per account. To apply the module more than once in the same account, give
each instance its own `stack_set_name`, `ssm_parameter_name` and role names.
