resource "aws_ecs_cluster" "main" {
  name = "platformops-cluster"

  setting {
    name  = "containerInsights"
    value = "disabled"
  }

  tags = {
    Name = "platformops-cluster"
  }
}
