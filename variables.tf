variable "aws_region" {
  description = "AWS region to deploy into."
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Prefix for resource names. Lowercase, because S3 bucket names are."
  type        = string
  default     = "tf-workspaces-lab"

  validation {
    condition     = can(regex("^[a-z0-9-]{3,30}$", var.project_name))
    error_message = "project_name must be 3-30 characters: lowercase letters, numbers and hyphens."
  }
}

variable "preview_workspace_pattern" {
  description = "Workspaces matching this regex are short-lived preview environments that reuse config/dev.yaml."
  type        = string
  default     = "^pr-[0-9]+$"
}
