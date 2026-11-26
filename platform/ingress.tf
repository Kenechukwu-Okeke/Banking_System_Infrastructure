# NGINX ingress controller. The chart exposes the controller through an AWS
# Network Load Balancer; Terraform never creates that load balancer itself.
resource "helm_release" "nginx_ingress" {
  name             = "nginx-ingress"
  repository       = "oci://ghcr.io/nginx/charts"
  chart            = "nginx-ingress"
  version          = var.nginx_ingress_chart_version
  namespace        = "nginx-ingress"
  create_namespace = true

  values = [yamlencode({
    controller = {
      replicaCount = var.ingress_replicas

      ingressClass = {
        name                = var.ingress_class_name
        create              = true
        setAsDefaultIngress = true
      }

      enableCertManager = true

      service = {
        type                  = "LoadBalancer"
        externalTrafficPolicy = "Local"
        annotations = {
          "service.beta.kubernetes.io/aws-load-balancer-type" = "nlb"
        }
      }
    }
  })]
}

# The load balancer is created by Kubernetes, not Terraform. Reading the Service
# afterwards is what surfaces the hostname a DNS record has to point at.
data "kubernetes_service_v1" "nginx_ingress" {
  metadata {
    name      = "nginx-ingress-controller"
    namespace = helm_release.nginx_ingress.namespace
  }

  depends_on = [helm_release.nginx_ingress]
}
