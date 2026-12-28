resource "aws_ecs_cluster" "main" {
  name = "${var.name}-cluster"
}

resource "aws_ecs_cluster_capacity_providers" "main" {
  cluster_name       = aws_ecs_cluster.main.name
  capacity_providers = ["FARGATE_SPOT"]
}

resource "aws_cloudwatch_log_group" "main" {
  name              = "/ecs/${var.name}-backend"
  retention_in_days = 7
}