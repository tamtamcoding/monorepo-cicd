# modules/ecr/main.tf

variable "name" {
  description = "Prefix for resource names, unique per environment"
  type        = string
}

resource "aws_ecr_repository" "nodejs_app" {
  name                 = "${var.name}-nodejs-app"
  image_tag_mutability = "IMMUTABLE"
}

output "repository_url" {
  value = aws_ecr_repository.nodejs_app.repository_url
}
