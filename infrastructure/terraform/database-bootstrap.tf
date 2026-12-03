resource "aws_iam_role" "database_bootstrap" {
  name = "platformops-database-bootstrap-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Principal = {
          Service = "ecs-tasks.amazonaws.com"
        }
        Action = "sts:AssumeRole"
      }
    ]
  })
}

resource "aws_iam_role_policy_attachment" "database_bootstrap_execution" {
  role = aws_iam_role.database_bootstrap.name

  policy_arn = "arn:aws:iam::aws:policy/service-role/AmazonECSTaskExecutionRolePolicy"
}

resource "aws_iam_role_policy" "database_bootstrap_secrets" {
  name = "platformops-database-bootstrap-secrets"
  role = aws_iam_role.database_bootstrap.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = [
          aws_db_instance.postgres.master_user_secret[0].secret_arn,
          aws_secretsmanager_secret.application_database.arn
        ]
      }
    ]
  })
}

resource "aws_cloudwatch_log_group" "database_bootstrap" {
  name              = "/ecs/platformops/database-bootstrap"
  retention_in_days = 7
}
