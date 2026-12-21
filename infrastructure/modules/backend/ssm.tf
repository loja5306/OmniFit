resource "aws_ssm_parameter" "db_user" {
  name  = "/${var.name}/db-user"
  type  = "SecureString"
  value = var.db_user
}

resource "aws_ssm_parameter" "db_password" {
  name  = "/${var.name}/db-password"
  type  = "SecureString"
  value = var.db_password
}

resource "aws_ssm_parameter" "db_name" {
  name  = "/${var.name}/db-name"
  type  = "String"
  value = var.name
}

resource "aws_ssm_parameter" "jwt_key" {
  name  = "/${var.name}/jwt-key"
  type  = "SecureString"
  value = var.jwt_key
}

resource "aws_ssm_parameter" "ecr_registry" {
  name  = "/${var.name}/ecr-registry"
  type  = "String"
  value = aws_ecr_repository.backend.repository_url
}

resource "aws_ssm_parameter" "frontend_url" {
  name  = "/${var.name}/frontend-url"
  type  = "String"
  value = var.frontend_url
}

resource "aws_ssm_parameter" "db_connection_string" {
  name  = "/${var.name}/db-connection-string"
  type  = "SecureString"
  value = "Host=${var.db_host};Port=${var.db_port};Database=${var.name};Username=${var.db_user};Password=${var.db_password}"
}