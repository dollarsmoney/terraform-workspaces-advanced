output "state_bucket_name" {
  value = aws_s3_bucket.state.bucket
}

output "backend_block" {
  description = "Paste into ../backend.tf, then run: terraform init -migrate-state"
  value       = <<-EOT
    terraform {
      backend "s3" {
        bucket       = "${aws_s3_bucket.state.bucket}"
        key          = "workspaces-demo/terraform.tfstate"
        region       = "${var.aws_region}"
        encrypt      = true
        use_lockfile = true
      }
    }
  EOT
}
