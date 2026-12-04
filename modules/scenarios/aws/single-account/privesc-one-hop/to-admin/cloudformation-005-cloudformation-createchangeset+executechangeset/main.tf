terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.prod]
    }
  }
}

# CloudFormation CreateChangeSet+ExecuteChangeSet privilege escalation scenario
#
# This scenario demonstrates how a principal with cloudformation:CreateChangeSet and
# cloudformation:ExecuteChangeSet permissions can inherit administrative permissions
# from an existing CloudFormation stack's service role by creating and executing a
# change set that modifies the stack to create privileged resources.

# Resource naming convention: pl-prod-cloudformation-005-to-admin-{resource-type}
# All resources use provider = aws.prod (single account scenario)

# Scenario-specific starting user
resource "aws_iam_user" "starting_user" {
  force_destroy = true
  provider      = aws.prod
  name          = "pl-prod-cloudformation-005-to-admin-starting-user"

  tags = {
    Name        = "pl-prod-cloudformation-005-to-admin-starting-user"
    Environment = var.environment
    Scenario    = "cloudformation-createchangeset+executechangeset"
    Purpose     = "starting-user"
  }
}

# Create access keys for the starting user
resource "aws_iam_access_key" "starting_user_key" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name
}

# Policy for the starting user with required and helpful permissions
resource "aws_iam_user_policy" "starting_user_policy" {
  provider = aws.prod
  name     = "pl-prod-cloudformation-005-to-admin-starting-user-policy"
  user     = aws_iam_user.starting_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationCreateChangeSet"
        Effect = "Allow"
        Action = [
          "cloudformation:CreateChangeSet"
        ]
        Resource = "*"
      },
      {
        Sid    = "RequiredForExploitationExecuteChangeSet"
        Effect = "Allow"
        Action = [
          "cloudformation:ExecuteChangeSet"
        ]
        Resource = "*"
      },
      {
        Sid    = "HelpfulForReconAndMonitoring"
        Effect = "Allow"
        Action = [
          "cloudformation:DescribeChangeSet",
          "cloudformation:DescribeStacks",
          "cloudformation:DescribeStackResource"
        ]
        Resource = "*"
      }
    ]
  })
}

# CloudFormation stack service role with administrative access
resource "aws_iam_role" "stack_role" {
  force_detach_policies = true
  provider              = aws.prod
  name                  = "pl-prod-cloudformation-005-to-admin-stack-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "cloudformation.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })

  tags = {
    Name        = "pl-prod-cloudformation-005-to-admin-stack-role"
    Environment = var.environment
    Scenario    = "cloudformation-createchangeset+executechangeset"
    Purpose     = "stack-service-role"
  }
}

# Attach AdministratorAccess to the stack service role
resource "aws_iam_role_policy_attachment" "stack_role_admin_access" {
  provider   = aws.prod
  role       = aws_iam_role.stack_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# IAM is eventually consistent: CloudFormation can assume the service role before
# AdministratorAccess is visible to it, failing the initial stack create with
# "no identity-based policy allows ...". Built-in terraform_data needs no extra provider.
resource "terraform_data" "stack_role_propagation_wait" {
  depends_on = [aws_iam_role_policy_attachment.stack_role_admin_access]

  provisioner "local-exec" {
    command = "sleep 20"
  }
}

# CloudFormation stack with an initial simple template
# This stack uses the admin service role and can be modified via change sets
resource "aws_cloudformation_stack" "target_stack" {
  provider = aws.prod
  name     = "pl-prod-cloudformation-005-to-admin-target-stack"

  iam_role_arn = aws_iam_role.stack_role.arn
  capabilities = ["CAPABILITY_NAMED_IAM"]

  # Wait for policy attachment to propagate
  depends_on = [terraform_data.stack_role_propagation_wait]

  # Initial template creates a simple S3 bucket
  template_body = jsonencode({
    AWSTemplateFormatVersion = "2010-09-09"
    Description              = "Initial CloudFormation stack for privilege escalation scenario"
    Resources = {
      InitialBucket = {
        Type = "AWS::S3::Bucket"
        Properties = {
          BucketName = "pl-cfn-005-admin-bucket-${var.account_id}-${var.resource_suffix}"
          Tags = [
            {
              Key   = "Name"
              Value = "pl-cfn-005-admin-bucket"
            },
            {
              Key   = "Environment"
              Value = var.environment
            },
            {
              Key   = "Scenario"
              Value = "cloudformation-createchangeset+executechangeset"
            },
            {
              Key   = "Purpose"
              Value = "initial-stack-resource"
            }
          ]
        }
      }
    }
    Outputs = {
      BucketName = {
        Description = "Name of the S3 bucket"
        Value = {
          Ref = "InitialBucket"
        }
      }
    }
  })

  # Ignore changes to template_body since demo/cleanup scripts modify the stack
  lifecycle {
    ignore_changes = [template_body]
  }

  tags = {
    Name        = "pl-prod-cloudformation-005-to-admin-target-stack"
    Environment = var.environment
    Scenario    = "cloudformation-createchangeset+executechangeset"
    Purpose     = "target-cloudformation-stack"
  }
}

# CTF flag stored in SSM Parameter Store. The attacker retrieves this after reaching
# administrator-equivalent permissions in the account. The flag lives in the victim
# (prod) account and is readable by any principal with ssm:GetParameter on the
# parameter ARN — in practice this means any admin-equivalent principal, since
# AdministratorAccess grants the required permission implicitly.
resource "aws_ssm_parameter" "flag" {
  provider    = aws.prod
  name        = "/pathfinding-labs/flags/cloudformation-005-to-admin"
  description = "CTF flag for the cloudformation-005 to-admin scenario"
  type        = "String"
  value       = var.flag_value

  tags = {
    Name        = "pl-prod-cloudformation-005-to-admin-flag"
    Environment = var.environment
    Scenario    = "cloudformation-createchangeset+executechangeset"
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
