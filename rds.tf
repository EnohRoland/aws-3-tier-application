resource "aws_db_subnet_group" "db_subnet_group" {
  name        = "db-subnet-group"
  description = "Subnet group for Aurora in private subnets"

  subnet_ids = [
    aws_subnet.private_db_az1.id, # us-east-1a
    aws_subnet.private_db_az2.id  # us-east-1b
  ]

  tags = {
    Name        = "DB-subnet-group"
    Environment = "Dev/Test"
  }
}

resource "aws_rds_cluster" "aurora_cluster" {
  cluster_identifier = "goshen-aurora-cluster"
  engine             = "aurora-mysql"
  engine_mode        = "provisioned"
  engine_version     = "8.0.mysql_aurora.3.04.0"
  database_name      = "goshendb"
  master_username    = "admin"
  master_password    = "Access8383#" # Use secrets manager for production!

  db_subnet_group_name = aws_db_subnet_group.db_subnet_group.name
  vpc_security_group_ids = [
    aws_security_group.app_sg.id,
    aws_security_group.db_sg.id
  ]

  backup_retention_period = 5
  preferred_backup_window = "07:00-09:00"
  skip_final_snapshot     = true

  tags = {
    Name        = "Goshen-Aurora-Cluster"
    Environment = "Dev/Test"
  }
}

resource "aws_rds_cluster_instance" "aurora_primary" {
  identifier          = "aurora-primary"
  cluster_identifier  = aws_rds_cluster.aurora_cluster.id
  instance_class      = "db.r5.large"
  engine              = aws_rds_cluster.aurora_cluster.engine
  engine_version      = aws_rds_cluster.aurora_cluster.engine_version
  publicly_accessible = false
  availability_zone   = "us-east-1a"

  tags = {
    Name        = "Aurora-Primary"
    Environment = "Dev/Test"
  }
}

resource "aws_rds_cluster_instance" "aurora_replica" {
  identifier          = "aurora-replica"
  cluster_identifier  = aws_rds_cluster.aurora_cluster.id
  instance_class      = "db.r5.large"
  engine              = aws_rds_cluster.aurora_cluster.engine
  engine_version      = aws_rds_cluster.aurora_cluster.engine_version
  publicly_accessible = false
  availability_zone   = "us-east-1b"

  tags = {
    Name        = "Aurora-Replica"
    Environment = "Dev/Test"
  }
}
