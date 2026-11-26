resource "helm_release" "cert_manager" {
  name             = "cert-manager"
  repository       = "https://charts.jetstack.io"
  chart            = "cert-manager"
  version          = var.cert_manager_chart_version
  namespace        = "cert-manager"
  create_namespace = true

  values = [yamlencode({
    crds = {
      enabled = true
    }
  })]
}

# The ClusterIssuer is a cert-manager CRD. A kubernetes_manifest resource would
# fail at plan time on a fresh cluster because the CRD does not exist yet, so it
# ships as a small local Helm chart instead. Helm resolves the CRD in the same
# apply, after the chart above has installed it.
resource "helm_release" "cluster_issuer" {
  name      = "cluster-issuer"
  chart     = "${path.module}/charts/cluster-issuer"
  namespace = helm_release.cert_manager.namespace

  values = [yamlencode({
    name             = var.cluster_issuer_name
    server           = var.letsencrypt_server
    ingressClassName = var.ingress_class_name
    email            = var.letsencrypt_email
  })]

  depends_on = [helm_release.cert_manager]
}
