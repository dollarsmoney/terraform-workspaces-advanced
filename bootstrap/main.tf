# Creates the S3 bucket that stores remote state for every workspace.
# Chicken-and-egg: this project keeps its OWN state locally (bootstrap/terraform.tfstate).

resource "random_id" "suffix" {
  byte_length = 3
}

resource "aws_s3_bucket" "state" {
  bucket = "tf-workspaces-lab-state-${random_id.suffix.hex}"

  # LAB ONLY so cleanup works. In real life use lifecycle { prevent_destroy = true }:
  # losing the state bucket means Terraform forgets everything it manages.
  force_destroy = true
}

# Every state write keeps the previous version, so a broken state can be rolled back.
resource "aws_s3_bucket_versioning" "state" {
  bucket = aws_s3_bucket.state.id

  versioning_configuration {
    status = "Enabled"
  }
}

# State can contain secrets in plain text: encrypt it at rest...
resource "aws_s3_bucket_server_side_encryption_configuration" "state" {
  bucket = aws_s3_bucket.state.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# ...and never make it public.
resource "aws_s3_bucket_public_access_block" "state" {
  bucket = aws_s3_bucket.state.id

  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = true
  restrict_public_buckets = true
}
