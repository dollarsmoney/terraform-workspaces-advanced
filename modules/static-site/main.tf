resource "aws_s3_bucket" "this" {
  bucket        = var.name
  force_destroy = var.force_destroy
}

# Exists only when versioning_enabled = true. count = 0 means "not in this environment".
resource "aws_s3_bucket_versioning" "this" {
  count  = var.versioning_enabled ? 1 : 0
  bucket = aws_s3_bucket.this.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_website_configuration" "this" {
  bucket = aws_s3_bucket.this.id

  index_document {
    suffix = "index.html"
  }

  error_document {
    key = "error.html"
  }
}

# INTENTIONALLY PUBLIC: this bucket is a public website. Public ACLs stay blocked;
# only the read-only bucket policy below is allowed. Never do this for data buckets.
resource "aws_s3_bucket_public_access_block" "this" {
  bucket = aws_s3_bucket.this.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "public_read" {
  bucket = aws_s3_bucket.this.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "PublicReadGetObject"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.this.arn}/*"
    }]
  })

  # AWS rejects a public policy until the public access block allows it.
  depends_on = [aws_s3_bucket_public_access_block.this]
}

resource "aws_s3_object" "index" {
  bucket       = aws_s3_bucket.this.id
  key          = "index.html"
  content_type = "text/html"

  content = templatefile("${path.module}/templates/index.html.tftpl", {
    env         = var.environment
    is_preview  = var.is_preview
    color       = var.banner_color
    bucket      = var.name
    versioning  = var.versioning_enabled
    logging     = var.access_logging_enabled
    extra_pages = var.extra_pages
  })
}

resource "aws_s3_object" "error" {
  bucket       = aws_s3_bucket.this.id
  key          = "error.html"
  content_type = "text/html"
  content      = "<h1>404: not found in the ${upper(var.environment)} environment</h1><p><a href=\"/index.html\">Back home</a></p>"
}

resource "aws_s3_object" "extra" {
  for_each = toset(var.extra_pages)

  bucket       = aws_s3_bucket.this.id
  key          = each.key
  content_type = "text/html"
  content      = "<h1>${each.key}</h1><p>Only some environments have this page. You're in <b>${upper(var.environment)}</b>.</p><p><a href=\"/index.html\">Back home</a></p>"
}
