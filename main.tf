

provider "aws" {
  region = "us-east-1" # change to your preferred region
}

# terraform {
#     required_providers {
#         aws = {
#         source  = "hashicorp/aws"
#         version = "~> 3.0"  # specify the version you need
#         }
#     }

#     required_version = ">= 0.12"
# }

resource "aws_s3_bucket" "my_bucket" {
  bucket = "goshen-s3-terraform" # must be globally unique
  #   acl    = "private"
  # lifecycle {
  #   prevent_destroy = true
  # }
  force_destroy = true


  tags = {
    Name        = "goshen-s3-terraform"
    Environment = "dev"
  }
}
# Create the IAM role
resource "aws_iam_role" "ec2_role" {
  name = "ec2-s3-ssm-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Principal = {
        Service = "ec2.amazonaws.com"
      }
      Action = "sts:AssumeRole"
    }]
  })
}

# Attach AmazonSSMManagedInstanceCore policy
resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

# Attach AmazonS3ReadOnlyAccess policy
resource "aws_iam_role_policy_attachment" "s3_readonly" {
  role       = aws_iam_role.ec2_role.name
  policy_arn = "arn:aws:iam::aws:policy/AmazonS3ReadOnlyAccess"
}

# Create instance profile so the role can be attached to an EC2 instance
resource "aws_iam_instance_profile" "ec2_instance_profile" {
  name = "ec2-s3-ssm-profile"
  role = aws_iam_role.ec2_role.name
}