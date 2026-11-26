# Immutable tags mean a pushed tag can never be overwritten, so the tag in a
# Deployment always identifies one specific build. Scan on push asks ECR to run
# its vulnerability scan automatically for every image.
resource "aws_ecr_repository" "this" {
  for_each = var.ecr_repositories

  name                 = "${var.project_name}-${each.value}"
  image_tag_mutability = "IMMUTABLE"

  image_scanning_configuration {
    scan_on_push = true
  }

  encryption_configuration {
    encryption_type = "AES256"
  }

  tags = {
    Name = "${var.project_name}-${each.value}"
  }
}
