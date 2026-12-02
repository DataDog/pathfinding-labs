terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.prod]
    }
  }
}

# SageMaker UpdateNotebook Lifecycle Config privilege escalation scenario
#
# This scenario demonstrates how a user with SageMaker update permissions can inject
# a malicious lifecycle configuration into an existing notebook instance to execute
# code with the notebook's admin execution role.

# Resource naming convention: pl-prod-sagemaker-005-to-admin-{resource-type}
# sagemaker-005 = SageMaker UpdateNotebook Lifecycle Config (pathfinding.cloud ID)

# Scenario-specific starting user
resource "aws_iam_user" "starting_user" {
  force_destroy = true
  provider      = aws.prod
  name          = "pl-prod-sagemaker-005-to-admin-starting-user"

  tags = {
    Name        = "pl-prod-sagemaker-005-to-admin-starting-user"
    Environment = var.environment
    Scenario    = "sagemaker-updatenotebook-lifecycle-config"
    Purpose     = "starting-user"
  }
}

# Create access keys for the starting user
resource "aws_iam_access_key" "starting_user_key" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name
}

# Policy granting SageMaker update permissions
resource "aws_iam_user_policy" "starting_user_policy" {
  provider = aws.prod
  name     = "pl-prod-sagemaker-005-to-admin-starting-user-policy"
  user     = aws_iam_user.starting_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationCreateLifecycleConfig"
        Effect = "Allow"
        Action = [
          "sagemaker:CreateNotebookInstanceLifecycleConfig"
        ]
        Resource = "*"
      },
      {
        Sid    = "RequiredForExploitationNotebookManagement"
        Effect = "Allow"
        Action = [
          "sagemaker:StopNotebookInstance",
          "sagemaker:UpdateNotebookInstance",
          "sagemaker:StartNotebookInstance"
        ]
        Resource = "arn:aws:sagemaker:*:${var.account_id}:notebook-instance/pl-prod-sagemaker-005-to-admin-notebook"
      },
      {
        Sid    = "HelpfulForReconAndMonitoring"
        Effect = "Allow"
        Action = [
          "sagemaker:DescribeNotebookInstance",
          "sagemaker:ListNotebookInstances",
          "iam:GetRole"
        ]
        Resource = "*"
      }
    ]
  })
}

# Notebook execution role (target admin role)
resource "aws_iam_role" "notebook_execution_role" {
  force_detach_policies = true
  provider              = aws.prod
  name                  = "pl-prod-sagemaker-005-to-admin-notebook-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "sagemaker.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })

  tags = {
    Name        = "pl-prod-sagemaker-005-to-admin-notebook-role"
    Environment = var.environment
    Scenario    = "sagemaker-updatenotebook-lifecycle-config"
    Purpose     = "notebook-execution-role"
  }
}

# Attach AdministratorAccess to the notebook execution role
resource "aws_iam_role_policy_attachment" "notebook_admin_access" {
  provider   = aws.prod
  role       = aws_iam_role.notebook_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# SageMaker Notebook Instance (vulnerable target)
resource "aws_sagemaker_notebook_instance" "target_notebook" {
  provider      = aws.prod
  name          = "pl-prod-sagemaker-005-to-admin-notebook"
  role_arn      = aws_iam_role.notebook_execution_role.arn
  instance_type = "ml.t3.medium"

  # Enable direct internet access and root access
  direct_internet_access = "Enabled"
  root_access            = "Enabled"

  # No lifecycle config initially - attacker will inject one
  lifecycle_config_name = null

  tags = {
    Name        = "pl-prod-sagemaker-005-to-admin-notebook"
    Environment = var.environment
    Scenario    = "sagemaker-updatenotebook-lifecycle-config"
    Purpose     = "vulnerable-notebook"
  }
}

resource "aws_ssm_parameter" "flag" {
  provider = aws.prod
  name     = "/pathfinding-labs/flags/sagemaker-005-to-admin"
  type     = "String"
  value    = var.flag_value

  tags = {
    Name     = "pl-prod-sagemaker-005-to-admin-flag"
    Scenario = "sagemaker-005-sagemaker-updatenotebook-lifecycle-config"
    Purpose  = "ctf-flag"
  }
}


# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.prod
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}
