variable "aws_region" {
  description = "Region the cluster runs in"
  type        = string
  default     = "us-west-1"
}

variable "state_bucket" {
  description = "S3 bucket that holds the infra stack state"
  type        = string
  default     = "banking-system-terraform-structure"
}

variable "ingress_class_name" {
  description = "IngressClass created by the NGINX ingress controller"
  type        = string
  default     = "nginx"
}

variable "ingress_replicas" {
  description = "Number of ingress controller replicas"
  type        = number
  default     = 2
}

variable "nginx_ingress_chart_version" {
  description = "Chart version; null installs the latest, pin it for reproducibility"
  type        = string
  default     = null
}

variable "cert_manager_chart_version" {
  description = "Chart version; null installs the latest"
  type        = string
  default     = null
}

variable "argocd_chart_version" {
  description = "Chart version; null installs the latest"
  type        = string
  default     = null
}

variable "argocd_hostname" {
  description = "Public hostname for the Argo CD UI"
  type        = string
  default     = "argocd.kenedevops.online"
}

variable "cluster_issuer_name" {
  description = "Name of the Let's Encrypt ClusterIssuer"
  type        = string
  default     = "letsencrypt-prod"
}

variable "letsencrypt_server" {
  description = "ACME server; use the staging URL while testing"
  type        = string
  default     = "https://acme-v02.api.letsencrypt.org/directory"
}

variable "letsencrypt_email" {
  description = "Contact email for the ACME account; empty omits it"
  type        = string
  default     = ""
}
