# modules/iam/main.tf

variable "name" {
  description = "Prefix for resource names, unique per environment"
  type        = string
}

resource "aws_iam_role" "ecs_task_role" {
  name = "${var.name}-task"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Action = "sts:AssumeRole"
      Effect = "Allow"
      Principal = {
        Service = "ecs-tasks.amazonaws.com"
      }
    }]
  })
}

output "ecs_task_role_arn" {
  value = aws_iam_role.ecs_task_role.arn
}
