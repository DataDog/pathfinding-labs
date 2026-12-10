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
  name          = "pl-prod-iam-009-to-bucket-starting-user"

  tags = {
    Name        = "pl-prod-iam-009-to-bucket-starting-user"
    Environment = var.environment
    Scenario    = "iam-attachrolepolicy"
    Purpose     = "starting-user"
  }
}

# Access key for the starting user
resource "aws_iam_access_key" "starting_user" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name
}

# Basic policy for starting user
resource "aws_iam_user_policy" "starting_user_basic" {
  provider = aws.prod
  name     = "pl-prod-iam-009-to-bucket-starting-user-policy"
  user     = aws_iam_user.starting_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationAssumeRole"
        Effect = "Allow"
        Action = [
          "sts:AssumeRole"
        ]
        Resource = "arn:aws:iam::${var.account_id}:role/pl-prod-iam-009-to-bucket-starting-role"
      },
      {
        Sid    = "HelpfulForReconAndMonitoring"
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:ListAllMyBuckets",
          "iam:ListAttachedRolePolicies",
          "iam:ListPolicies"

        ]
        Resource = "*"
      }
    ]
  })
}

# Target S3 bucket with sensitive data
resource "aws_s3_bucket" "target_bucket" {
  provider = aws.prod
  bucket   = "pl-prod-iam-009-to-bucket-${var.account_id}-${var.resource_suffix}"

  tags = {
    Name        = "pl-prod-iam-009-to-bucket-target-bucket"
    Environment = var.environment
    Scenario    = "iam-attachrolepolicy"
    Purpose     = "target-bucket"
  }
}

# Policy granting S3 access that can be attached during escalation
resource "aws_iam_policy" "bucket_access_policy" {
  provider    = aws.prod
  name        = "pl-prod-iam-009-to-bucket-access-policy"
  description = "Grants read/write access to the target S3 bucket"

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "s3:ListBucket",
          "s3:GetObject",
          "s3:PutObject"
        ]
        Resource = [
          aws_s3_bucket.target_bucket.arn,
          "${aws_s3_bucket.target_bucket.arn}/*"
        ]
      }
    ]
  })

  tags = {
    Name        = "pl-prod-iam-009-to-bucket-access-policy"
    Environment = var.environment
    Scenario    = "iam-attachrolepolicy"
    Purpose     = "bucket-access-policy"
  }
}

# Starting role with AttachRolePolicy permission on itself
resource "aws_iam_role" "starting_role" {
  force_detach_policies = true
  provider              = aws.prod
  name                  = "pl-prod-iam-009-to-bucket-starting-role"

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

  tags = {
    Name        = "pl-prod-iam-009-to-bucket-starting-role"
    Environment = var.environment
    Scenario    = "iam-attachrolepolicy"
    Purpose     = "starting-role"
  }
}

# Policy allowing AttachRolePolicy on itself (self-escalation)
resource "aws_iam_role_policy" "starting_role_policy" {
  provider = aws.prod
  name     = "AttachRolePolicyPermission"
  role     = aws_iam_role.starting_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationAttachRolePolicy"
        Effect = "Allow"
        Action = [
          "iam:AttachRolePolicy"
        ]
        Resource = aws_iam_role.starting_role.arn
      }
    ]
  })
}

# Sample sensitive file in the bucket
resource "aws_s3_object" "sensitive_file" {
  provider = aws.prod
  bucket   = aws_s3_bucket.target_bucket.id
  key      = "sensitive-data.txt"
  content  = "🎉 SUCCESS! You've accessed the S3 bucket via iam:AttachRolePolicy privilege escalation.\n\nAttack Path:\n1. User: pl-prod-iam-009-to-bucket-starting-user\n2. Assumed role: pl-prod-iam-009-to-bucket-starting-role\n3. Used iam:AttachRolePolicy to attach S3 policy to self\n4. Accessed this S3 bucket\n\nFlag: PATHFINDER-ATTACHROLEPOLICY-TO-BUCKET-2024"
  etag     = md5("🎉 SUCCESS! You've accessed the S3 bucket via iam:AttachRolePolicy privilege escalation.\n\nAttack Path:\n1. User: pl-prod-iam-009-to-bucket-starting-user\n2. Assumed role: pl-prod-iam-009-to-bucket-starting-role\n3. Used iam:AttachRolePolicy to attach S3 policy to self\n4. Accessed this S3 bucket\n\nFlag: PATHFINDER-ATTACHROLEPOLICY-TO-BUCKET-2024")
}

# CTF flag file in the target bucket
resource "aws_s3_object" "flag" {
  provider = aws.prod
  bucket   = aws_s3_bucket.target_bucket.id
  key      = "flag.txt"
  content  = var.flag_value
  etag     = md5(var.flag_value)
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
