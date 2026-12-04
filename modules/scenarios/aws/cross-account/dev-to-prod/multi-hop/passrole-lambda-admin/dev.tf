# Scenario-specific starting user in the dev account. Replaces the deprecated
# shared pl-pathfinding-starting-user-dev environment user and the CLI-profile
# auth mechanism: credentials come from Terraform outputs like every other
# scenario.
resource "aws_iam_user" "starting_user" {
  provider      = aws.dev
  force_destroy = true
  name          = "pl-dev-passrole-lambda-admin-starting-user"

  tags = {
    Name        = "pl-dev-passrole-lambda-admin-starting-user"
    Environment = "dev"
    Scenario    = "passrole-lambda-admin"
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

# Lambda prod updater role in dev environment that starting user can assume
resource "aws_iam_role" "lambda_prod_updater" {
  force_detach_policies = true
  provider              = aws.dev
  name                  = "pl-lambda-prod-updater"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowStartingUserToAssume"
        Effect = "Allow"
        Principal = {
          AWS = "arn:aws:iam::${var.dev_account_id}:user/${aws_iam_user.starting_user.name}"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

# Policy that allows the role to assume the prod lambda updater role
resource "aws_iam_role_policy" "lambda_prod_updater" {
  provider = aws.dev
  name     = "pl-lambda-prod-updater"
  role     = aws_iam_role.lambda_prod_updater.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid      = "RequiredForExploitationAssumeRole"
        Effect   = "Allow"
        Action   = "sts:AssumeRole"
        Resource = "arn:aws:iam::${var.prod_account_id}:role/pl-lambda-updater"
      }
    ]
  })
}


# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.dev
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}
