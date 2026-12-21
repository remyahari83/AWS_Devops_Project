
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


