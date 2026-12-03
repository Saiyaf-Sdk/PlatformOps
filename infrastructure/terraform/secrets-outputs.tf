output "application_database_secret_arn" {
  value = aws_secretsmanager_secret.application_database.arn
}

output "jwt_secret_arn" {
  value = aws_secretsmanager_secret.jwt.arn
}

output "backend_service_discovery_arn" {
  value = aws_service_discovery_service.backend.arn
}

output "backend_internal_hostname" {
  value = "backend.platformops.internal"
}
