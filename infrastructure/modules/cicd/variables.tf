variable "name" {
  type = string
}

variable "github_user" {
  type = string
}

variable "github_repo" {
  type = string
}

variable "ecr_repository_arn" {
  type = string
}

variable "ecs_service_arn" {
  type = string
}

variable "ecs_cluster_arn" {
  type = string
}

variable "ecs_execution_role_arn" {
  type = string
}

variable "migrations_task_definition_arn_without_revision" {
  type = string
}