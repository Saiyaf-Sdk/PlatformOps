resource "aws_db_subnet_group" "main" {
  name = "platformops-db-subnet-group"

  subnet_ids = [
    for subnet in aws_subnet.private : subnet.id
  ]

  tags = {
    Name = "platformops-db-subnet-group"
  }
}

resource "aws_db_instance" "postgres" {
  identifier     = "platformops-postgres"
  engine         = "postgres"
  engine_version = "16"
  instance_class = "db.t4g.micro"

  allocated_storage = 20
  storage_type      = "gp3"
  storage_encrypted = true

  db_name  = "platformops"
  username = "platformops_admin"
  port     = 5432

  manage_master_user_password = true

  db_subnet_group_name = aws_db_subnet_group.main.name

  vpc_security_group_ids = [
    aws_security_group.database.id
  ]

  publicly_accessible        = false
  multi_az                   = false
  auto_minor_version_upgrade = true

  backup_retention_period = 1

  deletion_protection       = true
  skip_final_snapshot       = false
  final_snapshot_identifier = "platformops-postgres-final"

  tags = {
    Name = "platformops-postgres"
  }
}
