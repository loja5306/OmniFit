locals {
  api_name           = "${var.name}-api"
  api_container_port = 8080
}

resource "aws_ecs_task_definition" "api" {
  family                   = local.api_name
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
    name         = local.api_name
    image        = "PLACEHOLDER" # Value is replaced on deployments
    essential    = true
    portMappings = [{ containerPort = local.api_container_port }]
    environment = [
      {
        name  = "ASPNETCORE_ENVIRONMENT"
        value = "Production"
      },
      {
        name  = "Jwt__Issuer"
        value = "omnifit_api"
      },
      {
        name  = "Jwt__Audience"
        value = "omnifit_web"
      },
      {
        name  = "AllowedOrigins__0"
        value = var.frontend_url
      }
    ]
    secrets = [
      {
        name      = "ConnectionStrings__DefaultConnection"
        valueFrom = aws_ssm_parameter.db_connection_string.arn
      },
      {
        name      = "Jwt__Key"
        valueFrom = aws_ssm_parameter.jwt_key.arn
      }
    ]
    logConfiguration = {
      logDriver = "awslogs"
      options = {
        awslogs-group         = aws_cloudwatch_log_group.main.name
        awslogs-region        = var.aws_region
        awslogs-stream-prefix = "api"
      }
    }
    healthCheck = {
      command     = ["CMD-SHELL", "curl -f http://localhost:${local.api_container_port}/health || exit 1"]
      interval    = 15
      timeout     = 5
      retries     = 2
      startPeriod = 30
    }
  }])
}

resource "aws_ecs_service" "main" {
  name            = local.api_name
  cluster         = aws_ecs_cluster.main.id
  task_definition = aws_ecs_task_definition.api.arn
  desired_count   = 1

  capacity_provider_strategy {
    capacity_provider = "FARGATE_SPOT"
    weight            = 1
  }

  network_configuration {
    subnets          = [var.public_subnet_id]
    security_groups  = [aws_security_group.ecs.id]
    assign_public_ip = true
  }

  service_registries {
    registry_arn   = aws_service_discovery_service.main.arn
    container_name = local.api_name
    container_port = local.api_container_port
  }

  deployment_circuit_breaker {
    enable   = true
    rollback = true
  }

  lifecycle {
    ignore_changes = [task_definition]
  }

  depends_on = [aws_ecs_cluster_capacity_providers.main]
}
