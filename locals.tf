locals {
  workspace = terraform.workspace

  # Preview environments: any workspace named like "pr-123" is a throwaway copy of dev.
  is_preview = can(regex(var.preview_workspace_pattern, local.workspace))

  # Each workspace reads config/<workspace>.yaml. No -var-file flags to forget.
  config_name = local.is_preview ? "dev" : local.workspace
  config_path = "${path.module}/config/${local.config_name}.yaml"
  has_config  = fileexists(local.config_path)

  # For an unknown workspace (e.g. "default") we load dev.yaml only so evaluation can
  # finish; the precondition on random_id.suffix then stops the run with a clear error.
  raw_config = yamldecode(file(local.has_config ? local.config_path : "${path.module}/config/dev.yaml"))

  settings = {
    banner_color           = tostring(local.raw_config.banner_color)
    versioning_enabled     = tobool(local.raw_config.versioning_enabled)
    force_destroy          = tobool(local.raw_config.force_destroy)
    extra_pages            = tonumber(local.raw_config.extra_pages)
    access_logging_enabled = tobool(local.raw_config.access_logging_enabled)
  }

  known_workspaces = sort([for f in fileset("${path.module}/config", "*.yaml") : trimsuffix(f, ".yaml")])

  # S3 names are global and every workspace makes its own bucket,
  # so the workspace name is part of the bucket name.
  bucket_name = "${var.project_name}-${local.workspace}-${random_id.suffix.hex}"

  extra_page_names = [for i in range(local.settings.extra_pages) : "page-${i + 1}.html"]
}
