
resource "random_id" "bucket_suffix" {
  byte_length = 4
}

# ------------------------------------------------
# 1. Input bucket - JSON database requests
# ------------------------------------------------

resource "aws_s3_bucket" "requests" {
  bucket = "db-automation-requests-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "Database Automation Requests"
    Environment = "Dev"
    Purpose     = "Database Provisioning Requests"
  }
}

# ------------------------------------------------
# 2. Backup bucket - RMAN backup files
# ------------------------------------------------

resource "aws_s3_bucket" "backups" {
  bucket = "db-automation-backups-${random_id.bucket_suffix.hex}"

  tags = {
    Name        = "Database Automation Backups"
    Environment = "Dev"
    Purpose     = "Oracle RMAN Backups"
  }
}

# ------------------------------------------------
# 3. Block public access on both buckets
# ------------------------------------------------

resource "aws_s3_bucket_public_access_block" "requests" {
  bucket = aws_s3_bucket.requests.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_public_access_block" "backups" {
  bucket = aws_s3_bucket.backups.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# ------------------------------------------------
# 4. Enable versioning
# ------------------------------------------------

resource "aws_s3_bucket_versioning" "requests" {
  bucket = aws_s3_bucket.requests.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_versioning" "backups" {
  bucket = aws_s3_bucket.backups.id

  versioning_configuration {
    status = "Enabled"
  }
}

# ------------------------------------------------
# 5. Enable server-side encryption
# ------------------------------------------------

resource "aws_s3_bucket_server_side_encryption_configuration" "requests" {
  bucket = aws_s3_bucket.requests.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "backups" {
  bucket = aws_s3_bucket.backups.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}
