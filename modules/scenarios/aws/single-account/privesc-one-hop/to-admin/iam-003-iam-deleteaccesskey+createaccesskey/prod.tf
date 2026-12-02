# iam-deleteaccesskey+createaccesskey privilege escalation scenario
#
# This scenario demonstrates how a user with iam:DeleteAccessKey and iam:CreateAccessKey
# can bypass AWS's 2-key limit by deleting an existing access key and creating a new one
# for an admin user to gain administrative access.
#
# Attack Path: starting_user → (iam:ListAccessKeys) → list existing keys →
#              (iam:DeleteAccessKey) → delete one key → (iam:CreateAccessKey) →
#              create new key for admin_user → admin access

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
  name          = "pl-prod-iam-003-to-admin-starting-user"

  tags = {
    Name        = "pl-prod-iam-003-to-admin-starting-user"
    Environment = var.environment
    Scenario    = "iam-deleteaccesskey+createaccesskey"
    Purpose     = "starting-user"
  }
}

# Create access keys for the starting user
resource "aws_iam_access_key" "starting_user_key" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name
}

# Policy for the starting user (can delete and create access keys for admin user)
resource "aws_iam_user_policy" "starting_user_policy" {
  provider = aws.prod
  name     = "pl-prod-iam-003-to-admin-starting-user-policy"
  user     = aws_iam_user.starting_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationDeleteAndCreateAccessKey"
        Effect = "Allow"
        Action = [
          "iam:DeleteAccessKey",
          "iam:CreateAccessKey"
        ]
        Resource = aws_iam_user.admin_user.arn
      },
      {
        Sid    = "HelpfulForExploitation"
        Effect = "Allow"
        Action = [
          "iam:ListAccessKeys",
          "iam:ListUsers",
          "iam:GetUser",
          "iam:ListAttachedUserPolicies",
          "sts:GetCallerIdentity"
        ]
        Resource = "*"
      }
    ]
  })
}

# Admin user that will be the target of privilege escalation
resource "aws_iam_user" "admin_user" {
  force_destroy = true
  provider      = aws.prod
  name          = "pl-prod-iam-003-to-admin-target-user"

  tags = {
    Name        = "pl-prod-iam-003-to-admin-target-user"
    Environment = var.environment
    Scenario    = "iam-deleteaccesskey+createaccesskey"
    Purpose     = "admin-target"
  }
}

# Policy granting admin access to the target user
resource "aws_iam_user_policy_attachment" "admin_access" {
  provider   = aws.prod
  user       = aws_iam_user.admin_user.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# Create two existing access keys for the admin user (demonstrating the 2-key limit)
resource "aws_iam_access_key" "admin_user_key_1" {
  provider = aws.prod
  user     = aws_iam_user.admin_user.name
}

resource "aws_iam_access_key" "admin_user_key_2" {
  provider = aws.prod
  user     = aws_iam_user.admin_user.name
}

# CTF flag stored in SSM Parameter Store. The attacker retrieves this after reaching
# administrator-equivalent permissions in the account. The flag lives in the victim
# (prod) account and is readable by any principal with ssm:GetParameter on the
# parameter ARN — in practice this means any admin-equivalent principal, since
# AdministratorAccess grants the required permission implicitly.
resource "aws_ssm_parameter" "flag" {
  provider    = aws.prod
  name        = "/pathfinding-labs/flags/iam-003-to-admin"
  description = "CTF flag for the iam-003 to-admin scenario"
  type        = "String"
  value       = var.flag_value

  tags = {
    Name        = "pl-prod-iam-003-to-admin-flag"
    Environment = var.environment
    Scenario    = "iam-deleteaccesskey+createaccesskey"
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
