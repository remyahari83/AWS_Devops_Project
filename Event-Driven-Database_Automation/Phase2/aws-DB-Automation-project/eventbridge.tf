# ------------------------------------------------
# 1. Enable EventBridge on S3 input bucket
# ------------------------------------------------

resource "aws_s3_bucket_notification" "requests_eventbridge" {
  bucket      = aws_s3_bucket.requests.id
  eventbridge = true
}

# ------------------------------------------------
# 2. EventBridge rule for new database requests
# ------------------------------------------------

resource "aws_cloudwatch_event_rule" "database_request" {
  name        = "database-request-uploaded"
  description = "Trigger database automation when a JSON request is uploaded"

  event_pattern = jsonencode({
    source = ["aws.s3"]

    "detail-type" = [
      "Object Created"
    ]

    detail = {
      bucket = {
        name = [
          aws_s3_bucket.requests.bucket
        ]
      }

      object = {
        key = [
          {
            prefix = "requests/"
          }
        ]
      }
    }
  })

  depends_on = [
    aws_s3_bucket_notification.requests_eventbridge
  ]

  tags = {
    Environment = "Dev"
    Purpose     = "Database Automation"
  }
}
