resource "aws_ecs_task_definition" "backend" {
  family                   = "platformops-backend"
  requires_compatibilities = ["FARGATE"]
  skip_destroy             = true
  network_mode             = "awsvpc"

  cpu    = "512"
  memory = "1024"

  execution_role_arn = "arn:aws:iam::962465354377:role/platformops-ecs-execution-role"

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "X86_64"
  }

  container_definitions = jsonencode([
    {
      name      = "backend"
      image     = "${aws_ecr_repository.backend.repository_url}:${var.deployment_image_tag}"
      essential = true

      portMappings = [
        {
          containerPort = 8081
          hostPort      = 8081
          protocol      = "tcp"
        }
      ]

      environment = [
        {
          name  = "SPRING_PROFILES_ACTIVE"
          value = "prod"
        },
        {
          name  = "PORT"
          value = "8081"
        },
        {
          name  = "DB_URL"
          value = "jdbc:postgresql://platformops-postgres.cxqyo4yqqqhn.ap-southeast-2.rds.amazonaws.com:5432/platformops?sslmode=require"
        },
        {
          name  = "DB_POOL_SIZE"
          value = "5"
        },
        {
          name  = "SEED_DEMO_DATA"
          value = "false"
        },
        {
          name  = "SWAGGER_ENABLED"
          value = "false"
        }
      ]

      secrets = [
        {
          name      = "DB_USERNAME"
          valueFrom = "arn:aws:secretsmanager:ap-southeast-2:962465354377:secret:platformops/development/database-Qo4UgB:username::"
        },
        {
          name      = "DB_PASSWORD"
          valueFrom = "arn:aws:secretsmanager:ap-southeast-2:962465354377:secret:platformops/development/database-Qo4UgB:password::"
        },
        {
          name      = "JWT_SECRET"
          valueFrom = "arn:aws:secretsmanager:ap-southeast-2:962465354377:secret:platformops/development/jwt-UgB1Hy"
        }
      ]

      logConfiguration = {
        logDriver = "awslogs"

        options = {
          awslogs-group         = "/ecs/platformops/backend"
          awslogs-region        = "ap-southeast-2"
          awslogs-stream-prefix = "ecs"
        }
      }
    }
  ])

  tags = {
    Project     = "PlatformOps"
    Environment = "Development"
    ManagedBy   = "Terraform"
  }
}
