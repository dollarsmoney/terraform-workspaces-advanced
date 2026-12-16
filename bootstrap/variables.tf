variable "aws_region" {
  description = "Region for the state bucket. Use the same region in ../backend.tf."
  type        = string
  default     = "us-east-1"
}
