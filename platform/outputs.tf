output "argocd_url" {
  value = "https://${var.argocd_hostname}"
}

output "argocd_admin_command" {
  description = "Prints the generated admin password"
  value       = "kubectl -n argocd get secret argocd-initial-admin-secret -o jsonpath='{.data.password}' | base64 -d"
}

output "load_balancer_hostname" {
  description = "Point a CNAME for your hostname at this value"
  value       = try(data.kubernetes_service_v1.nginx_ingress.status[0].load_balancer[0].ingress[0].hostname, "")
}

output "cluster_issuer" {
  value = var.cluster_issuer_name
}

output "ingress_class" {
  value = var.ingress_class_name
}
