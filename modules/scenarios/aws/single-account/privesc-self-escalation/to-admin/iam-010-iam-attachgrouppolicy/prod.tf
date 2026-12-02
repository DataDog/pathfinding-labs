terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 6.0"
      configuration_aliases = [aws.prod]
    }
  }
}

# Scenario-specific starting user
resource "aws_iam_user" "starting_user" {
  force_destroy = true
  provider      = aws.prod
  name          = "pl-prod-iam-010-to-admin-starting-user"

  tags = {
    Name        = "pl-prod-iam-010-to-admin-starting-user"
    Environment = var.environment
    Scenario    = "iam-010-iam-attachgrouppolicy"
    Purpose     = "starting-user"
  }
}

# Create access keys for the starting user
resource "aws_iam_access_key" "starting_user_key" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name
}

# IAM Group that the starting user will be a member of
resource "aws_iam_group" "vulnerable_group" {
  provider = aws.prod
  name     = "pl-prod-iam-010-to-admin-group"
}

# Add the starting user to the group
resource "aws_iam_user_group_membership" "starting_user_membership" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name

  groups = [
    aws_iam_group.vulnerable_group.name
  ]
}

# Policy that allows the user to attach policies to their own group (privilege escalation vector)
resource "aws_iam_user_policy" "attach_group_policy" {
  provider = aws.prod
  name     = "pl-prod-iam-010-to-admin-attachgrouppolicy-policy"
  user     = aws_iam_user.starting_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationAttachGroupPolicy"
        Effect = "Allow"
        Action = [
          "iam:AttachGroupPolicy"
        ]
        Resource = aws_iam_group.vulnerable_group.arn
      },
      {
        Sid    = "HelpfulForExploitation"
        Effect = "Allow"
        Action = [
          "sts:GetCallerIdentity",
          "iam:ListGroupsForUser",
          "iam:ListGroups",
          "iam:ListAttachedGroupPolicies",
          "iam:ListPolicies"
        ]
        Resource = "*"
      }
    ]
  })
}

# CTF flag stored in SSM Parameter Store. The attacker retrieves this after reaching
# administrator-equivalent permissions in the account. The flag lives in the victim
# (prod) account and is readable by any principal with ssm:GetParameter on the
# parameter ARN — in practice this means any admin-equivalent principal, since
# AdministratorAccess grants the required permission implicitly.
resource "aws_ssm_parameter" "flag" {
  provider    = aws.prod
  name        = "/pathfinding-labs/flags/iam-010-to-admin"
  description = "CTF flag for the iam-010 to-admin scenario"
  type        = "String"
  value       = var.flag_value

  tags = {
    Name        = "pl-prod-iam-010-to-admin-flag"
    Environment = var.environment
    Scenario    = "iam-010-iam-attachgrouppolicy"
    Purpose     = "ctf-flag"
  }
}


# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.prod
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}
