# Remote state in the existing bucket. Each module gets its own key, so the
# two stacks never share a state file.
terraform {
  backend "s3" {
    bucket       = "banking-system-terraform-structure"
    key          = "banking/infra/terraform.tfstate"
    region       = "var.aws_region"
    encrypt      = true
    use_lockfile = true
  }
}
