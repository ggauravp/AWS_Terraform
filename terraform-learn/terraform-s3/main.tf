terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"   # Use the official AWS provider
      version = "~> 4.0"          # Any version 4.x is allowed
    }
  }
}
    
# Configure AWS provider
provider "aws" {
  region = "us-east-1"  # Change to your preferred region
}

# Generate a random ID for unique bucket name
resource "random_id" "random_hex" {
  byte_length = 8
}

# Create S3 bucket with unique name
resource "aws_s3_bucket" "my_bucket" {
  bucket = format("my-bucket-%s", random_id.random_hex.hex)

  tags = {
    Name        = "MyBucket"
    Environment = "Dev"
  }
}

# Enable versioning on the S3 bucket
resource "aws_s3_bucket_versioning" "my_bucket_versioning" {
  bucket = aws_s3_bucket.my_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}
