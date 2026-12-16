# S3 server access logging, only where access_logging_enabled = true (prod).
# Every resource here uses count, so other environments simply don't have them.

data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "logs" {
  count = var.access_logging_enabled ? 1 : 0

  bucket = "${var.name}-logs"
  # LAB ONLY: AWS keeps writing logs, so without this the bucket could never be destroyed.
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "logs" {
  count  = var.access_logging_enabled ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}

# Let the S3 logging service write here, but only for OUR site bucket in OUR account.
resource "aws_s3_bucket_policy" "logs" {
  count  = var.access_logging_enabled ? 1 : 0
  bucket = aws_s3_bucket.logs[0].id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "S3ServerAccessLogs"
      Effect    = "Allow"
      Principal = { Service = "logging.s3.amazonaws.com" }
      Action    = "s3:PutObject"
      Resource  = "${aws_s3_bucket.logs[0].arn}/access/*"
      Condition = {
        ArnLike      = { "aws:SourceArn" = aws_s3_bucket.this.arn }
        StringEquals = { "aws:SourceAccount" = data.aws_caller_identity.current.account_id }
      }
    }]
  })

  depends_on = [aws_s3_bucket_public_access_block.logs]
}

resource "aws_s3_bucket_logging" "this" {
  count = var.access_logging_enabled ? 1 : 0

  bucket        = aws_s3_bucket.this.id
  target_bucket = aws_s3_bucket.logs[0].id
  target_prefix = "access/"

  depends_on = [aws_s3_bucket_policy.logs]
}
