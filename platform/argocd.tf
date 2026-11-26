# Argo CD runs in the cluster and pulls from Git. NGINX terminates TLS, so the
# server itself serves plain HTTP inside the cluster.
resource "helm_release" "argocd" {
  name             = "argocd"
  repository       = "https://argoproj.github.io/argo-helm"
  chart            = "argo-cd"
  version          = var.argocd_chart_version
  namespace        = "argocd"
  create_namespace = true

  values = [yamlencode({
    global = {
      domain = var.argocd_hostname
    }

    configs = {
      params = {
        "server.insecure" = true
      }
    }

    server = {
      ingress = {
        # The Ingress is applied separately, after DNS points at the load
        # balancer; see manifests/argocd-ingress.yaml in the repository.
        enabled = false
      }
    }
  })]

  depends_on = [
    helm_release.nginx_ingress,
    helm_release.cluster_issuer,
  ]
}
