resource "aws_ssm_parameter" "jwt_key" {
  name  = "/${var.name}/jwt-key"
  type  = "SecureString"
  value = var.jwt_key
}

resource "aws_ssm_parameter" "db_connection_string" {
  name  = "/${var.name}/db-connection-string"
  type  = "SecureString"
  value = "Host=${var.db_host};Port=${var.db_port};Database=${var.name};Username=${var.db_user};Password=${var.db_password}"
}