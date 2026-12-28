resource "aws_db_subnet_group" "aurora_subnets" {
  name       = "${var.name}-aurora-subnets"
  subnet_ids = var.subnet_ids
}

resource "aws_security_group" "aurora_sg" {
  name   = "${var.name}-aurora-sg"
  vpc_id = var.vpc_id
}

resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier     = "${var.name}-db-cluster"
  engine                 = "aurora-postgresql"
  engine_version         = "18.6"
  db_subnet_group_name   = aws_db_subnet_group.aurora_subnets.name
  vpc_security_group_ids = [aws_security_group.aurora_sg.id]

  database_name   = var.name
  master_username = var.db_user
  master_password = var.db_password

  storage_encrypted         = true
  deletion_protection       = true
  backup_retention_period   = 1
  skip_final_snapshot       = false
  final_snapshot_identifier = "${var.name}-final-db-snapshot"

  serverlessv2_scaling_configuration {
    min_capacity             = 0
    max_capacity             = 1
    seconds_until_auto_pause = 300
  }
}

resource "aws_rds_cluster_instance" "aurora_instance" {
  identifier         = "${var.name}-db-instance-1"
  cluster_identifier = aws_rds_cluster.aurora_cluster.id
  instance_class     = "db.serverless"
  engine             = aws_rds_cluster.aurora_cluster.engine
  engine_version     = aws_rds_cluster.aurora_cluster.engine_version
}