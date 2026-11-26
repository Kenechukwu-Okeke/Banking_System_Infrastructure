# Terraform: infrastructure for the banking system

Two root modules, applied in order. Each has its own key in the same state bucket,
so the two never share a state file.

| Folder | Creates | State key |
|---|---|---|
| `infra/` | VPC, subnets, EKS cluster, node group, add-ons, IAM, ECR, kubeconfig | `banking/infra/terraform.tfstate` |
| `platform/` | ingress-nginx, cert-manager, ClusterIssuer, Argo CD | `banking/platform/terraform.tfstate` |

`platform/` reads the cluster endpoint and CA certificate from `infra/`'s state.
That is why there are two modules and not one: the Helm and Kubernetes providers
must know the cluster's endpoint before the first plan, and in a single root
module those values are still unknown when the provider is configured, so the
plan fails.

Both backends point at `banking-system-terraform-structure` in `us-west-1`. That
bucket already exists and is not created by this code.

Versions: Terraform 1.17.2, AWS provider 6.74, Helm provider 3.3, Kubernetes
provider 3.5, Local provider 2.9.

## Before you start

- The bucket exists and your AWS identity can read and write it
- Terraform 1.17 or newer
- AWS CLI v2, authenticated to the target account
- `kubectl` and `helm` for the post-apply checks

Bucket versioning is not required by Terraform, but it is what lets you recover a
previous state object after a bad apply:

```bash
aws s3api put-bucket-versioning --bucket banking-system-terraform-structure \
  --versioning-configuration Status=Enabled
```

## Step 1: Apply the infrastructure

```bash
cd terraform/infra
cp terraform.tfvars.example terraform.tfvars   # optional; edit first
terraform init
terraform plan -out=tfplan
terraform apply tfplan
```

This takes fifteen to twenty minutes, mostly waiting on the EKS control plane,
then a few more for the node group.

Before applying, set `cluster_endpoint_public_access_cidrs` in
`terraform.tfvars` to your own address range. The default is `0.0.0.0/0`, which
exposes the Kubernetes API to the internet; keep that only for a short demo.

Two `t3.medium` nodes is the cost-conscious choice for this project. It leaves a
thin memory margin once the ingress controller, cert-manager and Argo CD are all
running.

## Step 2: Apply the platform

```bash
cd terraform/platform
terraform init
terraform apply
```

This installs the ingress controller, cert-manager, the Let's Encrypt
ClusterIssuer and Argo CD. It reads the cluster details from the infra state, so
the AWS CLI must be on your `PATH` for the provider's exec authentication.

Chart versions default to `null`, which installs the latest chart. Pin them in
`platform/variables.tf` before relying on a reproducible cluster.

## Step 3: Get the kubeconfig

Terraform writes a kubeconfig next to the infra module and uploads a copy to the
bucket:

```bash
cd terraform/infra
terraform output -raw kubeconfig_path    # ./kubeconfig.yaml
terraform output -raw kubeconfig_s3_uri  # s3://banking-system-terraform-structure/kubeconfig/banking-eks.yaml

export KUBECONFIG=$(terraform output -raw kubeconfig_path)
kubectl get nodes
```

Two nodes should report `Ready`.

The file authenticates with `aws eks get-token` rather than a static token, so it
keeps working as long as your AWS credentials do. It contains the cluster's
certificate authority data, which is public, and no secret. The copy in S3 is
encrypted with SSE-S3 but readable by anyone with bucket read access, so the
bucket policy is the control.

## Step 4: Give GitHub Actions its role

```bash
terraform -chdir=../infra output -raw ci_role_arn
```

Add that ARN to the application repository as an Actions secret named
`AWS_OIDC_ROLE_ARN`. The role trusts the account's existing GitHub OIDC provider
and only accepts tokens for the branches in `github_branches`.

Leave `create_github_oidc_provider = false`. Set it to `true` only on an account
that has never used GitHub OIDC, because a second provider with the same URL
cannot be created.

## Step 5: Deploy the application

```bash
terraform -chdir=../infra output ecr_repository_urls
terraform -chdir=platform output load_balancer_hostname
```

Use the repository URLs and the tag from the CI run in
`kubernetes/06-backend-deployment.yaml` and `kubernetes/08-frontend-deployment.yaml`,
then follow `kubernetes/README.md`.

DNS is managed at Namecheap. Create a CNAME for the application hostname pointing
at `load_balancer_hostname`, and another for the Argo CD hostname if you want the
UI.

## Node access

The node role carries `AmazonSSMManagedInstanceCore`, so nodes are reached with
Session Manager instead of SSH:

```bash
aws ssm start-session --target <instance-id>
```

No key pair is created and port 22 is not opened. This depends on the SSM agent
being present in the AMI; the EKS optimized AMIs include it, and a custom launch
template would have to install it otherwise.

## Destroying

Destroy the platform before the infrastructure. The ingress controller creates a
load balancer, so delete the Kubernetes resources first, or the VPC will refuse to
delete because the load balancer still holds its subnets.

```bash
cd terraform/platform && terraform destroy
cd ../infra && terraform destroy
```

The state bucket is not managed here, so it survives a destroy. Delete it by hand
only when nothing references it.

## Notes

- ECR repositories use immutable tags, so a tag can be pushed once. Re-running a
  build for the same commit fails at the push step. That is intended; the
  workflow tags with the commit SHA for exactly this reason.
- The cluster version defaults to whatever EKS offers as latest. Pin
  `cluster_version` in `infra/terraform.tfvars` for a stable upgrade path.
- The EBS CSI driver authenticates through EKS Pod Identity, so no static AWS
  credentials exist in the cluster.
