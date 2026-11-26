output "cluster_name" {
  value = aws_eks_cluster.this.name
}

output "cluster_endpoint" {
  value = aws_eks_cluster.this.endpoint
}

output "cluster_certificate_authority_data" {
  value     = aws_eks_cluster.this.certificate_authority[0].data
  sensitive = true
}

output "cluster_version" {
  value = aws_eks_cluster.this.version
}

output "node_group_name" {
  value = aws_eks_node_group.default.node_group_name
}

output "vpc_id" {
  value = aws_vpc.this.id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "ecr_repository_urls" {
  description = "Repository URL per image name, for the manifests and the workflow"
  value       = { for name, repo in aws_ecr_repository.this : name => repo.repository_url }
}

output "ci_role_arn" {
  description = "Value for the AWS_OIDC_ROLE_ARN secret in the application repository"
  value       = aws_iam_role.ci.arn
}

output "kubeconfig_command" {
  description = "Command that adds the cluster to your default kubeconfig"
  value       = "aws eks update-kubeconfig --region ${var.aws_region} --name ${aws_eks_cluster.this.name}"
}

output "kubeconfig_path" {
  description = "Generated kubeconfig on this machine"
  value       = local_file.kubeconfig.filename
}

output "kubeconfig_s3_uri" {
  description = "Generated kubeconfig in the state bucket"
  value       = "s3://${aws_s3_object.kubeconfig.bucket}/${aws_s3_object.kubeconfig.key}"
}
