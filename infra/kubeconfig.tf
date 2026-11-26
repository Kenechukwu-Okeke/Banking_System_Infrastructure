# Generates a kubeconfig for the new cluster, writes it next to this module and
# uploads it to the state bucket.
#
# The user entry uses `aws eks get-token` rather than a static token, so the file
# stays useful for as long as the caller's AWS credentials work. Nothing in it is
# a long-lived secret: the certificate authority data is public.
locals {
  kubeconfig = yamlencode({
    apiVersion      = "v1"
    kind            = "Config"
    current-context = local.cluster_name

    clusters = [{
      name = local.cluster_name
      cluster = {
        server                       = aws_eks_cluster.this.endpoint
        "certificate-authority-data" = aws_eks_cluster.this.certificate_authority[0].data
      }
    }]

    users = [{
      name = local.cluster_name
      user = {
        exec = {
          apiVersion = "client.authentication.k8s.io/v1beta1"
          command    = "aws"
          args = [
            "eks", "get-token",
            "--region", var.aws_region,
            "--cluster-name", aws_eks_cluster.this.name,
          ]
        }
      }
    }]

    contexts = [{
      name = local.cluster_name
      context = {
        cluster = local.cluster_name
        user    = local.cluster_name
      }
    }]
  })
}

resource "local_file" "kubeconfig" {
  content         = local.kubeconfig
  filename        = "${path.module}/kubeconfig.yaml"
  file_permission = "0600"
}

resource "aws_s3_object" "kubeconfig" {
  bucket                 = var.state_bucket
  key                    = var.kubeconfig_s3_key
  content                = local.kubeconfig
  server_side_encryption = "AES256"
  content_type           = "application/yaml"
}
