variable "subnet_ids" {
  type = list(string)
}

variable "vpc_id" {
  type = string
}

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