locals {
  migrations_name = "${var.name}-migrations"
}

resource "aws_ecs_task_definition" "migrations" {
  family                   = local.migrations_name
  network_mode             = "awsvpc"
  requires_compatibilities = ["FARGATE"]
  cpu                      = 256
  memory                   = 512
  execution_role_arn       = aws_iam_role.execution.arn

  runtime_platform {
    operating_system_family = "LINUX"
    cpu_architecture        = "ARM64"
  }

  container_definitions = jsonencode([{
    name       = local.migrations_name
    image      = "PLACEHOLDER" # Value is replaced on deployments
    essential  = true
    entryPoint = ["/app/efbundle"]
    environment = [
      {
        name  = "ASPNETCORE_ENVIRONMENT"
        value = "Production"
      }
    ]
    secrets = [
      {
        name      = "ConnectionStrings__DefaultConnection"
        valueFrom = aws_ssm_parameter.db_connection_string.arn
      }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.main.name
        awslogs-region        = var.aws_region
        awslogs-stream-prefix = "migrations"
      }
    }
  }])
}