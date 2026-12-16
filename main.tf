# One random suffix per workspace (each workspace has its own state).
resource "random_id" "suffix" {
  byte_length = 3

  lifecycle {
    # Guard rail: refuse workspaces that have no config/<name>.yaml and aren't previews.
    # Try it: terraform workspace select default && terraform plan
    precondition {
      condition     = local.has_config
      error_message = "Workspace \"${local.workspace}\" has no config/${local.workspace}.yaml. Use one of [${join(", ", local.known_workspaces)}] or a preview name matching ${var.preview_workspace_pattern} (e.g. pr-42)."
    }
  }
}

module "site" {
  source = "./modules/static-site"

  name                   = local.bucket_name
  environment            = local.workspace
  is_preview             = local.is_preview
  banner_color           = local.settings.banner_color
  versioning_enabled     = local.settings.versioning_enabled
  force_destroy          = local.settings.force_destroy
  access_logging_enabled = local.settings.access_logging_enabled
  extra_pages            = local.extra_page_names
}

# Runs after every plan/apply. A failed assertion is a WARNING, never a blocked apply.
check "site_is_up" {
  data "http" "home" {
    url = module.site.website_url

    retry {
      attempts     = 3
      min_delay_ms = 2000
    }
  }

  assert {
    condition     = data.http.home.status_code == 200
    error_message = "${module.site.website_url} returned HTTP ${data.http.home.status_code}, expected 200."
  }
}
