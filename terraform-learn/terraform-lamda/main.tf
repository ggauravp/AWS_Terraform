# Terraform configuration
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"   # Use the official AWS provider
      version = "~> 4.0"          # Any version 4.x is allowed
    }
  }
}

# AWS Provider Configuration
provider "aws" {
  region = "us-east-1"           # AWS region where resources will be created
  # Terraform will use default credentials from ~/.aws/credentials
}

# Create IAM Role for Lambda
resource "aws_iam_role" "lambda_role" {
  name = "terraform_aws_lambda_role"

  # IAM trust policy (JSON) allowing Lambda service to use this role
  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "lambda.amazonaws.com"  
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}
#  Principal: { "Service": "lambda.amazonaws.com" } ==> Allows AWS Lambda service to use this role

# Attach AWS Managed Policy to Lambda Role
resource "aws_iam_role_policy_attachment" "attach_iam_policy_to_iam_role" {
  role       = aws_iam_role.lambda_role.name
  # Attach AWS managed policy that gives Lambda permission to write logs to CloudWatch
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

# Archive Python code for Lambda
data "archive_file" "zip_the_python_code" {
  type        = "zip"
  source_dir  = "${path.module}/python/"                 # Folder containing Python code
  output_path = "${path.module}/python/lambda_function.zip"  # Output zip file
}

# Create Lambda Function
resource "aws_lambda_function" "terraform_lambda_func" {
  filename         = "${path.module}/python/lambda_function.zip"  # Path to zip
  function_name    = "terraform-lambda"                           # Lambda name
  role             = aws_iam_role.lambda_role.arn                 # IAM role ARN
  handler          = "lambda_function.lambda_handler"             # Python file & function
  runtime          = "python3.10"                                 # Python runtime
  depends_on       = [aws_iam_role_policy_attachment.attach_iam_policy_to_iam_role]
  
  # Ensures Terraform detects code changes and updates Lambda automatically
  source_code_hash = data.archive_file.zip_the_python_code.output_base64sha256
}

# Outputs
output "teraform_aws_role_output" {
  value = aws_iam_role.lambda_role.name   # Outputs IAM role name
}

output "teraform_aws_role_arn_output" {
  value = aws_iam_role.lambda_role.arn    # Outputs IAM role ARN
}
