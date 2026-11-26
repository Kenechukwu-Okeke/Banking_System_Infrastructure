# Reads the cluster details from the infra stack. This is what makes a single
# apply possible here: by the time this stack runs, the endpoint and CA are
# already known, so the Kubernetes and Helm providers can be configured.
data "terraform_remote_state" "infra" {
  backend = "s3"

  config = {
    bucket = var.state_bucket
    key    = "banking/infra/terraform.tfstate"
    region = var.aws_region
  }
}

locals {
  cluster_name     = data.terraform_remote_state.infra.outputs.cluster_name
  cluster_endpoint = data.terraform_remote_state.infra.outputs.cluster_endpoint
  cluster_ca       = data.terraform_remote_state.infra.outputs.cluster_certificate_authority_data
}
