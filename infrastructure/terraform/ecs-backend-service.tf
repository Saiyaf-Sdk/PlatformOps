resource "aws_ecs_service" "backend" {
  name            = "platformops-backend"
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.backend.arn

  desired_count    = 1
  launch_type      = "FARGATE"
  platform_version = "1.4.0"

  deployment_minimum_healthy_percent = 100
  deployment_maximum_percent         = 200

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  network_configuration {
    subnets = [
      aws_subnet.public["a"].id,
      aws_subnet.public["b"].id
    ]

    security_groups = [
      aws_security_group.backend.id
    ]

    assign_public_ip = true
  }

  service_registries {
    registry_arn = aws_service_discovery_service.backend.arn
  }

  wait_for_steady_state = true

  tags = {
    Name    = "platformops-backend"
    Project = "PlatformOps"
  }
}

output "backend_service_name" {
  value = aws_ecs_service.backend.name
}

