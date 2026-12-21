# =========================================================
# AWS Account
# =========================================================

data "aws_caller_identity" "current" {}

data "archive_file" "lambda_package" {
  type        = "zip"
  source_dir  = "${path.module}/lambda"
  output_path = "${path.module}/lambda.zip"
}