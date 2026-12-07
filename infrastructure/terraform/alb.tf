# Application Load Balancer
resource "aws_lb" "main" {
  name               = "platformops-alb"
  internal           = false
  load_balancer_type = "application"

  security_groups = [
    aws_security_group.alb.id
  ]

  subnets = [
    aws_subnet.public["a"].id,
    aws_subnet.public["b"].id
  ]

  enable_deletion_protection = false
  idle_timeout               = 300

  tags = {
    Name        = "platformops-alb"
    Project     = "PlatformOps"
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

# Frontend target group
resource "aws_lb_target_group" "frontend" {
  name        = "platformops-frontend-tg"
  port        = 80
  protocol    = "HTTP"
  target_type = "ip"
  vpc_id      = aws_vpc.main.id

  deregistration_delay = 30

  health_check {
    enabled             = true
    path                = "/healthz"
    protocol            = "HTTP"
    port                = "traffic-port"
    matcher             = "200"
    interval            = 30
    timeout             = 5
    healthy_threshold   = 2
    unhealthy_threshold = 3
  }

  tags = {
    Project     = "PlatformOps"
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}

# HTTP listener
resource "aws_lb_listener" "http" {
  load_balancer_arn = aws_lb.main.arn

  port     = 80
  protocol = "HTTP"

  default_action {
    type             = "forward"
    target_group_arn = aws_lb_target_group.frontend.arn
  }
}

# Application URL
output "alb_dns_name" {
  value = aws_lb.main.dns_name
}

output "application_url" {
  value = "http://${aws_lb.main.dns_name}"
}
