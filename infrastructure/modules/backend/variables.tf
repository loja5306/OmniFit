variable "name" {
  type = string
}

variable "db_user" {
  type      = string
  sensitive = true
}

variable "db_password" {
  type      = string
  sensitive = true
}

variable "jwt_key" {
  type      = string
  sensitive = true
}

variable "frontend_url" {
  type = string
}

variable "vpc_id" {
  type = string
}

variable "db_sg_id" {
  type = string
}

variable "db_host" {
  type = string
}

variable "db_port" {
  type = string
}