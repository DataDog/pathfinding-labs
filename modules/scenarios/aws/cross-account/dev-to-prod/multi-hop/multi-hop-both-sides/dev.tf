# Scenario-specific starting user in the dev account. Replaces the deprecated
# shared pl-pathfinding-starting-user-dev environment user and the ambient/
# profile auth mechanism: credentials come from Terraform outputs.
resource "aws_iam_user" "starting_user" {
  provider      = aws.dev
  force_destroy = true
  name          = "pl-dev-multi-hop-both-sides-starting-user"

  tags = {
    Name        = "pl-dev-multi-hop-both-sides-starting-user"
    Environment = "dev"
    Scenario    = "multi-hop-both-sides"
    Purpose     = "starting-user"
  }
}

resource "aws_iam_access_key" "starting_user" {
  provider = aws.dev
  user     = aws_iam_user.starting_user.name
}

terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 6.0"
      configuration_aliases = [aws.dev, aws.prod]
    }
  }
}

# Josh user in dev environment (admin user)
resource "aws_iam_user" "josh" {
  force_destroy = true
  provider      = aws.dev
  name          = "pl-Josh"
}

# Admin policy for Josh user
resource "aws_iam_user_policy" "josh_admin" {
  provider = aws.dev
  name     = "pl-Josh-admin"
  user     = aws_iam_user.josh.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect   = "Allow"
        Action   = "*"
        Resource = "*"
      }
    ]
  })
}

# Helpdesk role in dev environment
resource "aws_iam_role" "helpdesk" {
  force_detach_policies = true
  provider              = aws.dev
  name                  = "pl-helpdesk"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.dev_account_id}:user/${aws_iam_user.starting_user.name}"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Helpdesk policy with CreateLoginProfile permission
resource "aws_iam_policy" "helpdesk" {
  provider = aws.dev
  name     = "pl-helpdesk"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationCreateLoginProfile"
        Effect = "Allow"
        Action = [
          "iam:CreateLoginProfile",
        ]
        Resource = "*"
      },
      {
        Sid    = "HelpfulForExploitation"
        Effect = "Allow"
        Action = [
          "iam:GetLoginProfile",
          "iam:UpdateLoginProfile",
          "iam:DeleteLoginProfile",
          "iam:ListUsers",
          "iam:GetUser",
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach helpdesk policy to helpdesk role
resource "aws_iam_role_policy_attachment" "helpdesk" {
  provider   = aws.dev
  role       = aws_iam_role.helpdesk.name
  policy_arn = aws_iam_policy.helpdesk.arn
}


# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.dev
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}
