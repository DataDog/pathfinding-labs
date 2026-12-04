terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      version               = "~> 6.0"
      configuration_aliases = [aws.dev, aws.prod]
    }
  }
}

# Scenario-specific starting user in the dev account. Replaces the deprecated
# shared pl-pathfinding-starting-user-dev environment user and the CLI-profile
# auth mechanism: credentials come from Terraform outputs like every other
# scenario.
resource "aws_iam_user" "starting_user" {
  provider      = aws.dev
  force_destroy = true
  name          = "pl-dev-lambda-invoke-update-starting-user"

  tags = {
    Name        = "pl-dev-lambda-invoke-update-starting-user"
    Environment = "dev"
    Scenario    = "lambda-invoke-update"
    Purpose     = "starting-user"
  }
}

resource "aws_iam_access_key" "starting_user" {
  provider = aws.dev
  user     = aws_iam_user.starting_user.name
}

# Dev role that can invoke and update the prod Lambda function
resource "aws_iam_role" "dev_lambda_invoke_role" {
  force_detach_policies = true
  provider              = aws.dev
  name                  = "pl-dev-lambda-invoke-role"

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

# Policy that allows invoking and updating Lambda functions in prod
resource "aws_iam_policy" "dev_lambda_invoke_policy" {
  provider = aws.dev
  name     = "pl-dev-lambda-invoke-policy"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitation"
        Effect = "Allow"
        Action = [
          "lambda:InvokeFunction",
          "lambda:UpdateFunctionCode"
        ]
        Resource = "arn:aws:lambda:us-west-2:${var.prod_account_id}:function:pl-prod-hello-world-*"
      },
      {
        Sid    = "HelpfulForExploitation"
        Effect = "Allow"
        Action = [
          "lambda:GetFunction",
          "lambda:ListFunctions"
        ]
        Resource = "*"
      }
    ]
  })
}

# Attach the policy to the role
resource "aws_iam_role_policy_attachment" "dev_lambda_invoke_role" {
  provider   = aws.dev
  role       = aws_iam_role.dev_lambda_invoke_role.name
  policy_arn = aws_iam_policy.dev_lambda_invoke_policy.arn
}


# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.dev
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}
