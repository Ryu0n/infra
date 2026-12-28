resource "aws_elasticache_subnet_group" "this" {
  name       = var.subnet_group_name
  subnet_ids = var.subnet_ids
}

resource "aws_elasticache_cluster" "this" {
  cluster_id                 = var.cluster_name
  auto_minor_version_upgrade = false

  apply_immediately    = true
  replication_group_id = aws_elasticache_replication_group.this.id
}

resource "aws_elasticache_replication_group" "this" {
  replication_group_id = var.cluster_name
  description          = "replication group for redis"

  apply_immediately = true

  engine         = "redis"
  engine_version = var.engine_version
  node_type      = var.instance_type

  num_cache_clusters         = var.num_cache_clusters
  parameter_group_name       = var.parameter_group_name
  auto_minor_version_upgrade = false

  multi_az_enabled           = var.multi_az_enabled
  automatic_failover_enabled = var.automatic_failover_enabled

  subnet_group_name = aws_elasticache_subnet_group.this.name

  security_group_ids = [aws_security_group.this.id]

  at_rest_encryption_enabled = false
  transit_encryption_enabled = false

  snapshot_retention_limit = var.snapshot_retention_limit
  snapshot_window          = var.snapshot_window
}

resource "aws_security_group" "this" {
  name   = var.security_group_name
  vpc_id = var.vpc_id

  ingress {
    from_port   = 6379
    to_port     = 6379
    protocol    = "tcp"
    cidr_blocks = [var.vpc_cidr_block]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
