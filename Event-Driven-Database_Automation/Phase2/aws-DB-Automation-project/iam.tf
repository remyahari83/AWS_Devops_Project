
resource "aws_iam_role" "automation_role" {
  name = "automation-ec2-role"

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

resource "aws_iam_instance_profile" "automation_profile" {
  name = "automation-ec2-profile"
  role = aws_iam_role.automation_role.name
}

resource "aws_iam_role" "bastion_role" {
  name = "database-bastion-role"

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

resource "aws_iam_instance_profile" "bastion_profile" {
  name = "database-bastion-profile"
  role = aws_iam_role.bastion_role.name
}




resource "aws_iam_role_policy" "automation_s3_policy" {
  name = "automation-s3-access"
  role = aws_iam_role.automation_role.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "ReadDatabaseRequests"
        Effect = "Allow"
        Action = [
          "s3:GetObject"
        ]
        Resource = [
          "${aws_s3_bucket.requests.arn}/requests/*"
        ]
      },
      {
        Sid    = "UploadRMANBackups"
        Effect = "Allow"
        Action = [
          "s3:PutObject"
        ]
        Resource = [
          "${aws_s3_bucket.backups.arn}/rman/*"
        ]
      },
      {
        Sid    = "BucketLocation"
        Effect = "Allow"
        Action = [
          "s3:GetBucketLocation"
        ]
        Resource = [
          aws_s3_bucket.requests.arn,
          aws_s3_bucket.backups.arn
        ]
      }
    ]
  })
}

resource "aws_iam_role" "lambda_ssm_role" {
  name = "database-automation-lambda-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Principal = {
        Service = "lambda.amazonaws.com"
      }

      Action = "sts:AssumeRole"
    }]
  })
}

# allow lambda to write cloudwatch logs

resource "aws_iam_role_policy_attachment" "lambda_logs" {
  role = aws_iam_role.lambda_ssm_role.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

#Allow lambda to execute SSM commands on Automation EC2 instance.


data "aws_region" "current" {}

data "aws_partition" "current" {}

resource "aws_iam_role_policy" "lambda_ssm_policy" {
  name = "lambda-send-ssm-command"
  role = aws_iam_role.lambda_ssm_role.id

  policy = jsonencode({
    Version = "2012-10-17"

    Statement = [{
      Effect = "Allow"

      Action = [
        "ssm:SendCommand"
      ]

      Resource = [
        aws_instance.automation.arn,
        "arn:${data.aws_partition.current.partition}:ssm:${data.aws_region.current.name}::document/AWS-RunShellScript"
      ]
    }]
  })
}


