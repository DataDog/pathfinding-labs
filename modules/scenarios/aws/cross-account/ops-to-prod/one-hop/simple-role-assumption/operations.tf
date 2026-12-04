# Scenario-specific starting user in the operations account. Replaces the
# deprecated shared pl-pathfinding-starting-user-operations environment user
# and the CLI-profile auth mechanism: credentials come from Terraform outputs.
resource "aws_iam_user" "starting_user" {
  provider      = aws.operations
  force_destroy = true
  name          = "pl-ops-simple-role-assumption-starting-user"

  tags = {
    Name        = "pl-ops-simple-role-assumption-starting-user"
    Environment = "operations"
    Scenario    = "simple-role-assumption"
    Purpose     = "starting-user"
  }
}

resource "aws_iam_access_key" "starting_user" {
  provider = aws.operations
  user     = aws_iam_user.starting_user.name
}

resource "aws_iam_role" "ops_role_with_assumeRole_star" {
  force_detach_policies = true
  provider              = aws.operations
  name                  = "pl-x-account-ops-role-with-assume-role-star"

  assume_role_policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Effect = "Allow",
        Principal = {
          AWS = "arn:aws:iam::${var.operations_account_id}:user/${aws_iam_user.starting_user.name}"
        },
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_policy" "assume_role_star_policy" {
  provider    = aws.operations
  name        = "pl-x-account-assume-role-star-policy"
  description = "Allows the operations account to assume any role"

  policy = jsonencode({
    Version = "2012-10-17",
    Statement = [
      {
        Sid      = "RequiredForExploitationAssumeRole"
        Effect   = "Allow",
        Action   = "sts:AssumeRole",
        Resource = "*"
      },
      {
        Sid    = "HelpfulForExploitation"
        Effect = "Allow"
        Action = [
          "iam:ListRoles",
          "iam:GetRole"
        ]
        Resource = "*"
      }
    ]
  })
}

// attach the policy 
resource "aws_iam_policy_attachment" "assume_role_star_policy_attachment" {
  provider   = aws.operations
  name       = "pl-x-account-assume-role-star-policy-attachment"
  roles      = [aws_iam_role.ops_role_with_assumeRole_star.name]
  policy_arn = aws_iam_policy.assume_role_star_policy.arn
}



# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.operations
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}
