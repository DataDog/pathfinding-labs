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
  name          = "pl-prod-iam-001-to-admin-starting-user"
}

# Access key for the starting user
resource "aws_iam_access_key" "starting_user" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name
}

# Basic policy for starting user (minimal permissions)
resource "aws_iam_user_policy" "starting_user_basic" {
  provider = aws.prod
  name     = "pl-prod-iam-001-to-admin-starting-user-policy"
  user     = aws_iam_user.starting_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "HelpfulForExploitationIdentity"
        Effect = "Allow"
        Action = [
          "iam:ListPolicyVersions",
          "iam:GetPolicyVersion",
          "iam:GetUser"

        ]
        Resource = "*"
      },
      {
        Sid    = "RequiredForExploitationAssumeRole"
        Effect = "Allow"
        Action = [
          "sts:AssumeRole"
        ]
        Resource = "arn:aws:iam::${var.prod_account_id}:role/pl-prod-iam-001-to-admin-starting-role"
      }
    ]
  })
}

# Role that can escalate its own privileges by creating new policy versions
resource "aws_iam_role" "starting_role" {
  force_detach_policies = true
  provider              = aws.prod
  name                  = "pl-prod-iam-001-to-admin-starting-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = aws_iam_user.starting_user.arn
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Policy that allows the role to create new versions of policies attached to itself
resource "aws_iam_policy" "privesc_policy" {
  provider    = aws.prod
  name        = "pl-prod-iam-001-to-admin-policy"
  description = "Allows the role to create new versions of policies for privilege escalation"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationCreatePolicyVersion"
        Effect = "Allow"
        Action = [
          "iam:CreatePolicyVersion"
        ]
        Resource = "arn:aws:iam::${var.prod_account_id}:policy/pl-prod-iam-001-to-admin-policy"
      },
      {
        Sid    = "HelpfulForExploitationListVersions"
        Effect = "Allow"
        Action = [
          "iam:ListPolicyVersions"
        ]
        Resource = "arn:aws:iam::${var.prod_account_id}:policy/pl-prod-iam-001-to-admin-policy"
      },
      {
        Sid    = "HelpfulForExploitationGetPolicyVersion"
        Effect = "Allow"
        Action = [
          "iam:GetPolicyVersion"
        ]
        Resource = "arn:aws:iam::${var.prod_account_id}:policy/pl-prod-iam-001-to-admin-policy"
      },
      {
        Sid    = "HelpfulForExploitationListAttachedRolePolicies"
        Effect = "Allow"
        Action = [
          "iam:ListAttachedRolePolicies"
        ]
        Resource = aws_iam_role.starting_role.arn
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "privesc_policy_attachment" {
  provider   = aws.prod
  role       = aws_iam_role.starting_role.name
  policy_arn = aws_iam_policy.privesc_policy.arn
}

# CTF flag stored in SSM Parameter Store. Readable by any principal with ssm:GetParameter on
# this parameter — in practice this means any admin-equivalent principal, since the new policy
# version granting Action:* on Resource:* provides the required permission.
resource "aws_ssm_parameter" "flag" {
  provider    = aws.prod
  name        = "/pathfinding-labs/flags/iam-001-to-admin"
  description = "CTF flag for the iam-001 to-admin scenario"
  type        = "String"
  value       = var.flag_value

  tags = {
    Name     = "pl-prod-iam-001-to-admin-flag"
    Scenario = "iam-createpolicyversion"
    Purpose  = "ctf-flag"
  }
}


# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
# Attached to both starting_user and starting_role so discovery works
# symmetrically regardless of which principal the harness operates as
# after the AssumeRole hop.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.prod
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}

resource "aws_iam_role_policy_attachment" "recon_baseline_role" {
  provider   = aws.prod
  role       = aws_iam_role.starting_role.name
  policy_arn = var.recon_baseline_policy_arn
}
