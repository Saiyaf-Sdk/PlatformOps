resource "aws_ecs_task_definition" "database_bootstrap" {
  family                   = "platformops-database-bootstrap"
  requires_compatibilities = ["FARGATE"]
  network_mode             = "awsvpc"
  cpu                      = "256"
  memory                   = "512"

  execution_role_arn = aws_iam_role.database_bootstrap.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = "database-bootstrap"
      image     = "public.ecr.aws/docker/library/postgres:16-alpine"
      essential = true

      entryPoint = ["/bin/sh", "-c"]

      command = [
        file("${path.module}/scripts/bootstrap-database.sh")
      ]

      environment = [
        {
          name  = "PGHOST"
          value = aws_db_instance.postgres.address
        },
        {
          name  = "PGPORT"
          value = "5432"
        },
        {
          name  = "PGDATABASE"
          value = "platformops"
        }
      ]

      secrets = [
        {
          name      = "PGUSER"
          valueFrom = "${aws_db_instance.postgres.master_user_secret[0].secret_arn}:username::"
        },
        {
          name      = "PGPASSWORD"
          valueFrom = "${aws_db_instance.postgres.master_user_secret[0].secret_arn}:password::"
        },
        {
          name      = "APP_PASSWORD"
          valueFrom = "${aws_secretsmanager_secret.application_database.arn}:password::"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          awslogs-group         = aws_cloudwatch_log_group.database_bootstrap.name
          awslogs-region        = "ap-southeast-2"
          awslogs-stream-prefix = "bootstrap"
        }
      }
    }
  ])
}

output "database_bootstrap_task_arn" {
  value = aws_ecs_task_definition.database_bootstrap.arn
}
