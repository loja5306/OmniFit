output "certificate_validation_record" {
  value = tolist(aws_acm_certificate.main.domain_validation_options)[0]
}

output "api_gateway_target_domain_name" {
  value = aws_apigatewayv2_domain_name.main.domain_name_configuration[0].target_domain_name
}

output "ecr_repository_arn" {
  value = aws_ecr_repository.backend.arn
}

output "ecs_service_arn" {
  value = aws_ecs_service.main.arn
}

output "ecs_cluster_arn" {
  value = aws_ecs_cluster.main.arn
}

output "ecs_execution_role_arn" {
  value = aws_iam_role.execution.arn
}

output "migrations_task_definition_arn_without_revision" {
  value = aws_ecs_task_definition.migrations.arn_without_revision
}