resource "aws_lambda_function" "database_trigger" {
  function_name = "database-automation-trigger"

  role = aws_iam_role.lambda_ssm_role.arn

  handler = "trigger_automation.lambda_handler"
  runtime = "python3.12"

  filename         = data.archive_file.lambda_package.output_path
  source_code_hash = data.archive_file.lambda_package.output_base64sha256

  timeout     = 30
  memory_size = 128

  environment {
    variables = {
      AUTOMATION_INSTANCE_ID = aws_instance.automation.id
      REQUEST_BUCKET         = aws_s3_bucket.requests.bucket
    }
  }

  depends_on = [
    aws_iam_role_policy_attachment.lambda_logs,
    aws_iam_role_policy.lambda_ssm_policy
  ]

  tags = {
    Environment = "Dev"
    Purpose     = "Database Automation"
  }
}

#connect eventbridge to lambda.

resource "aws_cloudwatch_event_target" "lambda_target" {
  rule      = aws_cloudwatch_event_rule.database_request.name
  target_id = "DatabaseAutomationLambda"
  arn       = aws_lambda_function.database_trigger.arn

  depends_on = [
    aws_lambda_permission.allow_eventbridge
  ]
}

# Allow event bridge to invoke lambda:
resource "aws_lambda_permission" "allow_eventbridge" {
  statement_id  = "AllowEventBridgeInvoke"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.database_trigger.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.database_request.arn
}

