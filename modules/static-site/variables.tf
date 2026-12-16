variable "name" {
  description = "Bucket name. Globally unique; '-logs' is appended for the log bucket."
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,56}[a-z0-9]$", var.name))
    error_message = "name must be 3-58 chars of lowercase letters, numbers and hyphens (S3 rules, leaving room for '-logs')."
  }
}

variable "environment" {
  description = "Environment / workspace name shown on the page."
  type        = string
}

variable "is_preview" {
  description = "Whether this is a short-lived preview environment."
  type        = bool
  default     = false
}

variable "banner_color" {
  description = "CSS colour of the page header."
  type        = string
}

variable "versioning_enabled" {
  description = "Keep previous versions of objects."
  type        = bool
  default     = false
}

variable "force_destroy" {
  description = "Allow destroy to delete the bucket even when it still holds objects."
  type        = bool
  default     = false
}

variable "access_logging_enabled" {
  description = "Write S3 server access logs to a separate private bucket."
  type        = bool
  default     = false
}

variable "extra_pages" {
  description = "File names of extra pages to create (e.g. [\"page-1.html\"])."
  type        = list(string)
  default     = []
}
