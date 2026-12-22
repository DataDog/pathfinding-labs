terraform {
  required_providers {
    aws = {
      source                = "hashicorp/aws"
      configuration_aliases = [aws.prod]
    }
  }
}

# SageMaker UpdateNotebookInstanceLifecycleConfig privilege escalation scenario
#
# This scenario demonstrates how a user with sagemaker:UpdateNotebookInstanceLifecycleConfig
# can inject a malicious OnStart script into an EXISTING lifecycle configuration that is
# already attached to a notebook instance. When the notebook restarts, the injected script
# executes with the notebook's admin execution role.
#
# Key difference from sagemaker-005: the lifecycle config already exists and is attached
# to the notebook at creation time. The attacker updates it in-place rather than creating
# a new one and attaching it via UpdateNotebookInstance.

# Resource naming convention: pl-prod-sagemaker-006-to-admin-{resource-type}
# sagemaker-006 = SageMaker UpdateNotebookInstanceLifecycleConfig (pathfinding.cloud ID)

# ---------------------------------------------------------------------------
# 1. Scenario-specific starting user
# ---------------------------------------------------------------------------

# force_destroy = true lets Terraform clean up any policies, access keys,
# login profiles, or group memberships the demo attaches out-of-band so
# destroy still succeeds if the user disables the scenario without first
# running cleanup_attack.sh.
resource "aws_iam_user" "starting_user" {
  force_destroy = true
  provider      = aws.prod
  name          = "pl-prod-sagemaker-006-to-admin-starting-user"

  tags = {
    Name        = "pl-prod-sagemaker-006-to-admin-starting-user"
    Environment = var.environment
    Scenario    = "sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig"
    Purpose     = "starting-user"
  }
}

resource "aws_iam_access_key" "starting_user_key" {
  provider = aws.prod
  user     = aws_iam_user.starting_user.name
}

# Starting user policy: required + helpful permissions
resource "aws_iam_user_policy" "starting_user_policy" {
  provider = aws.prod
  name     = "pl-prod-sagemaker-006-to-admin-starting-user-policy"
  user     = aws_iam_user.starting_user.name

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "RequiredForExploitationUpdateLifecycleConfig"
        Effect = "Allow"
        Action = [
          "sagemaker:UpdateNotebookInstanceLifecycleConfig"
        ]
        Resource = "*"
      },
      {
        Sid    = "HelpfulForNotebookManagement"
        Effect = "Allow"
        Action = [
          "sagemaker:StopNotebookInstance",
          "sagemaker:StartNotebookInstance"
        ]
        Resource = "arn:aws:sagemaker:*:${var.account_id}:notebook-instance/pl-prod-sagemaker-006-to-admin-notebook"
      },
      {
        Sid    = "HelpfulForReconAndMonitoring"
        Effect = "Allow"
        Action = [
          "sagemaker:DescribeNotebookInstance",
          "sagemaker:DescribeNotebookInstanceLifecycleConfig",
          "sagemaker:ListNotebookInstances",
          "iam:GetRole"
        ]
        Resource = "*"
      },
      {
        Sid    = "StagingAndProofBucketAccess"
        Effect = "Allow"
        Action = [
          "s3:PutObject",
          "s3:GetObject",
          "s3:ListBucket"
        ]
        Resource = [
          aws_s3_bucket.proof_bucket.arn,
          "${aws_s3_bucket.proof_bucket.arn}/*"
        ]
      },
      {
        Sid    = "TagNotebook"
        Effect = "Allow"
        Action = [
          "sagemaker:AddTags"
        ]
        Resource = "*"
      }
    ]
  })
}

# Situational-awareness baseline (pl-recon-baseline, created by the
# environment module): read-only IAM enumeration for blind play.
resource "aws_iam_user_policy_attachment" "recon_baseline" {
  provider   = aws.prod
  user       = aws_iam_user.starting_user.name
  policy_arn = var.recon_baseline_policy_arn
}

# ---------------------------------------------------------------------------
# 2. Notebook execution role (admin target)
# ---------------------------------------------------------------------------

# force_detach_policies = true lets Terraform detach managed policies the demo
# may attach out-of-band so destroy succeeds without a prior cleanup run.
resource "aws_iam_role" "notebook_execution_role" {
  force_detach_policies = true
  provider              = aws.prod
  name                  = "pl-prod-sagemaker-006-to-admin-notebook-role"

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
    Name        = "pl-prod-sagemaker-006-to-admin-notebook-role"
    Environment = var.environment
    Scenario    = "sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig"
    Purpose     = "notebook-execution-role"
  }
}

# Attach AdministratorAccess to the notebook execution role (admin-equivalent)
resource "aws_iam_role_policy_attachment" "notebook_admin_access" {
  provider   = aws.prod
  role       = aws_iam_role.notebook_execution_role.name
  policy_arn = "arn:aws:iam::aws:policy/AdministratorAccess"
}

# ---------------------------------------------------------------------------
# 3. CTF flag in SSM Parameter Store
# ---------------------------------------------------------------------------

resource "aws_ssm_parameter" "flag" {
  provider    = aws.prod
  name        = "/pathfinding-labs/flags/sagemaker-006-to-admin"
  description = "CTF flag for the sagemaker-006-to-admin scenario"
  type        = "String"
  value       = var.flag_value

  tags = {
    Name        = "pl-prod-sagemaker-006-to-admin-flag"
    Environment = var.environment
    Scenario    = "sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig"
    Purpose     = "ctf-flag"
  }
}

# ---------------------------------------------------------------------------
# 4. S3 bucket for staging scripts and proof of exploitation
# ---------------------------------------------------------------------------

# The starting user stages the malicious lifecycle script here.
# The OnStart script (running as the notebook role) reads the flag from SSM
# and writes proof to this bucket.
resource "aws_s3_bucket" "proof_bucket" {
  provider      = aws.prod
  bucket        = "pl-prod-sagemaker-006-to-admin-proof-${var.account_id}-${var.resource_suffix}"
  force_destroy = true

  tags = {
    Name        = "pl-prod-sagemaker-006-to-admin-proof-bucket"
    Environment = var.environment
    Scenario    = "sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig"
    Purpose     = "proof-bucket"
  }
}

resource "aws_s3_bucket_public_access_block" "proof_bucket" {
  provider = aws.prod
  bucket   = aws_s3_bucket.proof_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ---------------------------------------------------------------------------
# 5. SageMaker Notebook Instance Lifecycle Configuration (pre-existing substrate)
# ---------------------------------------------------------------------------

# This lifecycle config is created BEFORE the notebook and attached at
# creation time. The attacker's exploit is to update this config in-place
# with a malicious OnStart script via UpdateNotebookInstanceLifecycleConfig.
resource "aws_sagemaker_notebook_instance_lifecycle_configuration" "lifecycle_config" {
  provider = aws.prod
  name     = "pl-prod-sagemaker-006-to-admin-lifecycle-config"

  # Benign placeholder — the demo_attack.sh will overwrite this with a
  # malicious payload; cleanup_attack.sh will restore it.
  on_start = base64encode("#!/bin/bash\necho \"placeholder lifecycle script\"\nexit 0\n")

  tags = {
    Name        = "pl-prod-sagemaker-006-to-admin-lifecycle-config"
    Environment = var.environment
    Scenario    = "sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig"
    Purpose     = "lifecycle-config"
  }
}

# ---------------------------------------------------------------------------
# 6. SageMaker Notebook Instance (vulnerable target)
# ---------------------------------------------------------------------------

resource "aws_sagemaker_notebook_instance" "target_notebook" {
  provider      = aws.prod
  name          = "pl-prod-sagemaker-006-to-admin-notebook"
  role_arn      = aws_iam_role.notebook_execution_role.arn
  instance_type = "ml.t3.medium"

  # Lifecycle config attached at creation time — this is the substrate
  # the attacker will modify in-place
  lifecycle_config_name = aws_sagemaker_notebook_instance_lifecycle_configuration.lifecycle_config.name

  # Enable direct internet access and root access
  direct_internet_access = "Enabled"
  root_access            = "Enabled"

  tags = {
    Name        = "pl-prod-sagemaker-006-to-admin-notebook"
    Environment = var.environment
    Scenario    = "sagemaker-006-sagemaker-updatenotebookinstancelifecycleconfig"
    Purpose     = "vulnerable-notebook"
  }
}
