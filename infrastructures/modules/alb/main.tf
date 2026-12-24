# modules/alb/main.tf

variable "name" {
  description = "Prefix for resource names, unique per environment"
  type        = string
}

variable "vpc_id" {
  description = "The ID of the VPC"
  type        = string
}

variable "public_subnets" {
  description = "List of public subnet IDs"
  type        = list(string)
}

variable "security_group_id" {
  description = "Security Group ID for ALB"
  type        = string
}

resource "aws_lb" "app_lb" {
  name               = "${var.name}-alb"
  internal           = false
  load_balancer_type = "application"
  security_groups    = [var.security_group_id]
  subnets            = var.public_subnets

  enable_deletion_protection = false

  tags = {
    Name = "${var.name}-alb"
  }
}

# CodeDeploy moves traffic between these two groups
resource "aws_lb_target_group" "app_tg" {
  for_each    = toset(["blue", "green"])
  name        = "${var.name}-${each.key}"
  port        = 80
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = var.vpc_id

  health_check {
    path                = "/"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 2
    matcher             = "200-299"
  }

  tags = {
    Name = "${var.name}-${each.key}"
  }
}

resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.app_lb.arn
  port              = "80"
  protocol          = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.app_tg["blue"].arn
  }

  # CodeDeploy owns the active group after the first deployment
  lifecycle {
    ignore_changes = [default_action]
  }
}

output "dns_name" {
  value = aws_lb.app_lb.dns_name
}

output "listener_arn" {
  value = aws_lb_listener.http.arn
}

output "target_group_arn" {
  value = aws_lb_target_group.app_tg["blue"].arn

  # A service can only attach once the listener is using the group
  depends_on = [aws_lb_listener.http]
}

output "target_group_names" {
  value = [for color in ["blue", "green"] : aws_lb_target_group.app_tg[color].name]
}
