# Remote state in the existing bucket. Each module gets its own key, so the
# two stacks never share a state file.
terraform {
  backend "s3" {
    bucket       = "banking-system-terraform-structure"
    key          = "banking/platform/terraform.tfstate"
    region       = "us-west-1"
    encrypt      = true
    use_lockfile = true
  }
}
