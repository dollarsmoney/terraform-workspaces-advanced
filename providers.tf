provider "aws" {
  region = var.aws_region

  # Stamped on every AWS resource, so the console shows which workspace owns it.
  # Preview workspaces (pr-N) are also tagged Ephemeral = "true" for easy cleanup.
  default_tags {
    tags = merge(
      {
        Project     = var.project_name
        Environment = terraform.workspace
        ManagedBy   = "terraform"
      },
      local.is_preview ? { Ephemeral = "true" } : {},
    )
  }
}
