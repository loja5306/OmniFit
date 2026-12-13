output "endpoint" {
  value = aws_rds_cluster.aurora_cluster.endpoint
}

output "port" {
  value = aws_rds_cluster.aurora_cluster.port
}

output "security_group_id" {
  value = aws_security_group.aurora_sg.id
}