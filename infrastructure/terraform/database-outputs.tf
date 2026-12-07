output "database_address" {
  value = aws_db_instance.postgres.address
}

output "database_port" {
  value = aws_db_instance.postgres.port
}

output "database_name" {
  value = aws_db_instance.postgres.db_name
}

output "database_jdbc_url" {
  value = "jdbc:postgresql://${aws_db_instance.postgres.address}:5432/platformops?sslmode=require"
}

output "database_master_secret_arn" {
  value = aws_db_instance.postgres.master_user_secret[0].secret_arn
}
