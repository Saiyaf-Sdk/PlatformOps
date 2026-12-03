resource "aws_secretsmanager_secret" "application_database" {
  name                    = "platformops/development/database"
  description             = "PlatformOps application database credentials"
  recovery_window_in_days = 7
}

resource "aws_secretsmanager_secret" "jwt" {
  name                    = "platformops/development/jwt"
  description             = "PlatformOps JWT signing secret"
  recovery_window_in_days = 7
}

resource "aws_iam_role_policy" "ecs_secrets" {
  name = "platformops-ecs-secrets-access"
  role = aws_iam_role.ecs_execution.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Effect = "Allow"
        Action = [
          "secretsmanager:GetSecretValue"
        ]
        Resource = [
          aws_secretsmanager_secret.application_database.arn,
          aws_secretsmanager_secret.jwt.arn
        ]
      }
    ]
  })
}
