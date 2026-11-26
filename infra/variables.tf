variable "aws_region" {
  description = "Region to deploy into"
  type        = string
  default     = "us-west-1"
}

variable "project_name" {
  description = "Prefix used for every resource name"
  type        = string
  default     = "banking"
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"
}

variable "cluster_version" {
  description = "Kubernetes version for EKS; null lets EKS pick its default"
  type        = string
  default     = null
}

variable "cluster_endpoint_public_access_cidrs" {
  description = "CIDRs allowed to reach the public Kubernetes API endpoint"
  type        = list(string)
  default     = ["0.0.0.0/0"]
}

variable "node_instance_type" {
  description = "Instance type for the managed node group"
  type        = string
  default     = "t3.medium"
}

variable "node_desired_size" {
  description = "Desired number of worker nodes"
  type        = number
  default     = 2
}

variable "node_min_size" {
  description = "Minimum number of worker nodes"
  type        = number
  default     = 2
}

variable "node_max_size" {
  description = "Maximum number of worker nodes"
  type        = number
  default     = 4
}

variable "github_repository" {
  description = "GitHub repository allowed to assume the CI role, as owner/name"
  type        = string
  default     = "Kenechukwu-Okeke/Banking_System"
}

variable "github_branches" {
  description = "Branches whose workflows may assume the CI role"
  type        = list(string)
  default     = ["main", "devops"]
}

variable "create_github_oidc_provider" {
  description = "Create the GitHub OIDC provider; set false to use an existing one"
  type        = bool
  default     = false
}

variable "state_bucket" {
  description = "S3 bucket that holds state; also where the kubeconfig is uploaded"
  type        = string
  default     = "banking-system-terraform-structure"
}

variable "kubeconfig_s3_key" {
  description = "Object key for the generated kubeconfig"
  type        = string
  default     = "kubeconfig/banking-eks.yaml"
}

variable "ecr_repositories" {
  description = "ECR repositories to create"
  type        = set(string)
  default     = ["backend", "frontend"]
}
