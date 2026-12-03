resource "aws_cloudwatch_log_group" "frontend" {
  name              = "/ecs/platformops/frontend"
  retention_in_days = 7
}

resource "aws_cloudwatch_log_group" "backend" {
  name              = "/ecs/platformops/backend"
  retention_in_days = 7
}
