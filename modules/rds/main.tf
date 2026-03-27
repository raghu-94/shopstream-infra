# ── RDS Aurora PostgreSQL Module ─────────────────────────────────
# Creates: Aurora cluster, cluster instances, subnet group,
# parameter group, security group, KMS key for encryption at rest

# KMS key for encrypting RDS storage at rest
resource "aws_kms_key" "rds" {
  description             = "${var.environment}-rds-encryption-key"
  deletion_window_in_days = 7
  enable_key_rotation     = true
  tags                    = { Name = "${var.environment}-rds-kms" }
}

resource "aws_kms_alias" "rds" {
  name          = "alias/${var.environment}-rds"
  target_key_id = aws_kms_key.rds.key_id
}

# Security group — only allow inbound from EKS node CIDR
resource "aws_security_group" "rds" {
  name        = "${var.environment}-rds-sg"
  description = "Aurora PostgreSQL security group — allow only EKS nodes"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5432
    to_port     = 5432
    protocol    = "tcp"
    cidr_blocks = var.allowed_cidr_blocks
    description = "PostgreSQL from EKS private subnets"
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = { Name = "${var.environment}-rds-sg" }
}

# RDS subnet group — places Aurora in private subnets (no internet access)
resource "aws_db_subnet_group" "main" {
  name        = "${var.environment}-aurora-subnet-group"
  description = "Aurora subnet group for ${var.environment}"
  subnet_ids  = var.subnet_ids
  tags        = { Name = "${var.environment}-aurora-subnet-group" }
}

# Parameter group for PostgreSQL tuning
resource "aws_rds_cluster_parameter_group" "main" {
  name        = "${var.environment}-aurora-pg-params"
  family      = "aurora-postgresql15"
  description = "Aurora PostgreSQL 15 parameter group for ${var.environment}"

  parameter {
    name  = "log_connections"
    value = "1"
  }
  parameter {
    name  = "log_disconnections"
    value = "1"
  }
}

# Aurora cluster — multi-AZ for high availability
resource "aws_rds_cluster" "main" {
  cluster_identifier      = "${var.environment}-aurora-cluster"
  engine                  = "aurora-postgresql"
  engine_version          = var.engine_version
  database_name           = var.database_name
  master_username         = var.master_username

  # Password from AWS Secrets Manager — never in state file or tfvars
  manage_master_user_password = true
  master_user_secret_kms_key_id = aws_kms_key.rds.key_id

  db_subnet_group_name            = aws_db_subnet_group.main.name
  vpc_security_group_ids          = [aws_security_group.rds.id]
  db_cluster_parameter_group_name = aws_rds_cluster_parameter_group.main.name

  # Encryption at rest with customer-managed KMS key
  storage_encrypted = true
  kms_key_id        = aws_kms_key.rds.arn

  # Backups retained for 7 days
  backup_retention_period   = 7
  preferred_backup_window   = "02:00-03:00"
  deletion_protection       = var.environment == "prod" ? true : false
  skip_final_snapshot       = var.environment == "prod" ? false : true
  final_snapshot_identifier = var.environment == "prod" ? "${var.environment}-final-snapshot-${formatdate("YYYYMMDD", timestamp())}" : null

  tags = { Name = "${var.environment}-aurora-cluster", Environment = var.environment }
}

# Aurora instances — one writer + one reader per environment
resource "aws_rds_cluster_instance" "writer" {
  identifier         = "${var.environment}-aurora-writer"
  cluster_identifier = aws_rds_cluster.main.id
  instance_class     = var.instance_class
  engine             = aws_rds_cluster.main.engine
  engine_version     = aws_rds_cluster.main.engine_version
  tags               = { Name = "${var.environment}-aurora-writer", Role = "writer" }
}

resource "aws_rds_cluster_instance" "reader" {
  count              = var.environment == "prod" ? 1 : 0   # reader only in prod
  identifier         = "${var.environment}-aurora-reader-${count.index}"
  cluster_identifier = aws_rds_cluster.main.id
  instance_class     = var.instance_class
  engine             = aws_rds_cluster.main.engine
  engine_version     = aws_rds_cluster.main.engine_version
  tags               = { Name = "${var.environment}-aurora-reader", Role = "reader" }
}
