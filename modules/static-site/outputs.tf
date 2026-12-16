output "bucket_name" {
  value = aws_s3_bucket.this.bucket
}

output "bucket_arn" {
  value = aws_s3_bucket.this.arn
}

output "website_url" {
  value = "http://${aws_s3_bucket_website_configuration.this.website_endpoint}"
}

output "extra_pages" {
  value = sort(keys(aws_s3_object.extra))
}

output "access_log_bucket" {
  value = var.access_logging_enabled ? aws_s3_bucket.logs[0].bucket : null
}
