# STAGE 3: remote state.
#
# Until you uncomment this, state is LOCAL:
#   default workspace  -> ./terraform.tfstate
#   other workspaces   -> ./terraform.tfstate.d/<workspace>/terraform.tfstate
#
# After you uncomment it and run `terraform init -migrate-state`, state lives in S3:
#   default workspace  -> s3://<bucket>/workspaces-demo/terraform.tfstate
#   other workspaces   -> s3://<bucket>/env:/<workspace>/workspaces-demo/terraform.tfstate
#                                       ^^^^ workspace_key_prefix (default "env:")
#
# Note: a backend block can't use variables or terraform.workspace. It's the same for
# ALL workspaces, and that's the point: workspaces are just different keys inside it.

# terraform {
#   backend "s3" {
#     bucket       = "PASTE_STATE_BUCKET_NAME_HERE" # output of bootstrap/ (terraform output -raw state_bucket_name)
#     key          = "workspaces-demo/terraform.tfstate"
#     region       = "us-east-1"
#     encrypt      = true
#     use_lockfile = true # S3-native locking: creates a .tflock object during plan/apply
#     # workspace_key_prefix = "env:"  # the default; change it to e.g. "environments"
#   }
# }
