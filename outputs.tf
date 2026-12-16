output "workspace" {
  value = terraform.workspace
}

output "is_preview" {
  value = local.is_preview
}

output "bucket_name" {
  value = module.site.bucket_name
}

output "website_url" {
  description = "Open this in a browser."
  value       = module.site.website_url
}

output "versioning_enabled" {
  value = local.settings.versioning_enabled
}

output "extra_pages" {
  value = module.site.extra_pages
}

output "access_log_bucket" {
  description = "Bucket receiving access logs (null when logging is off)."
  value       = module.site.access_log_bucket
}
