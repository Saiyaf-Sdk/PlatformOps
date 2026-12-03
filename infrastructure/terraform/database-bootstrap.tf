resource "aws_cloudwatch_log_group" "database_bootstrap" {
  name              = "/ecs/platformops/database-bootstrap"
  retention_in_days = 7
}
