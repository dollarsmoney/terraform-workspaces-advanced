# The resources used to live directly in the root module. moved blocks tell Terraform
# "same object, new address", so existing workspaces are updated in place instead of
# destroyed and recreated. Keep this file until every workspace has been applied once.

moved {
  from = aws_s3_bucket.site
  to   = module.site.aws_s3_bucket.this
}

moved {
  from = aws_s3_bucket_versioning.site
  to   = module.site.aws_s3_bucket_versioning.this
}

moved {
  from = aws_s3_bucket_website_configuration.site
  to   = module.site.aws_s3_bucket_website_configuration.this
}

moved {
  from = aws_s3_bucket_public_access_block.site
  to   = module.site.aws_s3_bucket_public_access_block.this
}

moved {
  from = aws_s3_bucket_policy.public_read
  to   = module.site.aws_s3_bucket_policy.public_read
}

moved {
  from = aws_s3_object.index
  to   = module.site.aws_s3_object.index
}

moved {
  from = aws_s3_object.error
  to   = module.site.aws_s3_object.error
}

moved {
  from = aws_s3_object.extra
  to   = module.site.aws_s3_object.extra
}
