# terraform-workspaces-advanced

One Terraform codebase that deploys **dev**, **staging**, **prod** and short-lived **preview** environments on AWS, using Terraform workspaces.
Each environment is a small S3 static website that shows which workspace it came from.

## What is a workspace?

A workspace is a **separate state file for the same code**. `terraform apply` in `dev` only reads and writes dev's state, so it can't touch prod.
Inside the code, `terraform.workspace` returns the current name, so each environment can get different settings.

```
same .tf files ──┬── workspace dev      → dev state      → dev bucket
                 ├── workspace staging  → staging state  → staging bucket
                 └── workspace prod     → prod state     → prod bucket
```

## Layout

| Path | What it is |
|---|---|
| `*.tf` (root) | The stack you run workspaces against |
| `config/<workspace>.yaml` | Settings per workspace, loaded automatically by name |
| `modules/static-site/` | Reusable module: bucket, website, policy, pages, optional logging |
| `bootstrap/` | Creates the S3 bucket for remote state (run once) |
| `moved.tf` | Moves old resource addresses into the module without recreating them |
| `.github/workflows/` | CI: `fmt`, `validate`, `tflint` |

## Quick start

Needs Terraform ≥ 1.10 and AWS credentials.

```bash
terraform init
terraform workspace new dev        # or: terraform workspace select dev
terraform apply                    # open the website_url output

terraform workspace new prod
terraform apply                    # versioning, access logging, extra pages

terraform workspace list
terraform workspace show           # check this before every apply
```

After `apply` in the `dev` workspace, the bucket appears in S3 with the workspace name in it:

![dev workspace bucket in the S3 console](docs/images/dev-bucket-in-s3.png)

## Advanced concepts in this repo

- **Per-workspace config**: `config/prod.yaml` is read in the `prod` workspace via `yamldecode(file(...))`. No `-var-file` flags to forget.
- **Guard rail**: a `precondition` refuses to run in `default` or any workspace without a config file.
- **Preview environments**: any workspace named `pr-<number>` reuses dev's config and is tagged `Ephemeral = true`.
  ```bash
  terraform workspace new pr-42 && terraform apply
  terraform destroy && terraform workspace select dev && terraform workspace delete pr-42
  ```
- **Conditional resources**: `count` and `for_each` give prod versioning, access logging and extra pages, while dev gets none of them.
- **Module refactor with `moved` blocks**: resources moved into `modules/static-site` keep their real infrastructure.
- **`check` block**: after each apply, an HTTP request confirms the site returns 200. A failure is a warning only.
- **Remote state + locking**: S3 backend with `use_lockfile = true`. Each workspace is stored at `env:/<workspace>/…`.

## Move state to S3

```bash
cd bootstrap && terraform init && terraform apply
terraform output -raw backend_block    # paste into ../backend.tf
cd .. && terraform init -migrate-state # answer "yes" to migrate all workspaces
```

## When not to use workspaces

Use them for near-identical copies of one stack. Use separate directories, accounts or backends when environments need different credentials, strong isolation or very different structure.
Note that HCP Terraform "workspaces" are a different concept.

## Cleanup

Destroy each workspace from inside it, delete the workspaces, then destroy `bootstrap/` last.

```bash
for ws in dev staging prod; do terraform workspace select $ws && terraform destroy; done
terraform workspace select default
terraform workspace delete dev && terraform workspace delete staging && terraform workspace delete prod
```
