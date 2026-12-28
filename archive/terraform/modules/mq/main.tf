data "aws_secretsmanager_random_password" "user" {
  password_length     = 16
  exclude_punctuation = true
}

resource "aws_mq_broker" "this" {
  broker_name = local.broker_name

  configuration {
    id       = aws_mq_configuration.rabbit.id
    revision = aws_mq_configuration.rabbit.latest_revision
  }

  apply_immediately          = true
  auto_minor_version_upgrade = true
  publicly_accessible        = false
  deployment_mode            = var.deployment_mode

  engine_type        = var.engine_type
  engine_version     = var.engine_version
  host_instance_type = var.host_instance_type
  security_groups    = [aws_security_group.mq.id]


  encryption_options {
    use_aws_owned_key = true
  }

  user {
    username = var.username
    password = data.aws_secretsmanager_random_password.user.random_password
  }

  maintenance_window_start_time {
    day_of_week = "SUNDAY"
    time_of_day = "06:00"
    time_zone   = "UTC"
  }

  lifecycle {
    ignore_changes = [user, engine_version]
  }

  tags = {
    Name = local.broker_name
    Role = "broker"
  }
}

resource "aws_mq_configuration" "rabbit" {
  description    = "rabbit mq config"
  name           = local.mq_config_name
  engine_type    = "RabbitMQ"
  engine_version = var.engine_version

  data = <<DATA
# Management header is set to true to enable Content-Type-Options, Frame-Options, and HSTS headers by default
secure.management.http.headers.enabled = true
# Default RabbitMQ delivery acknowledgement timeout is 30 minutes
consumer_timeout = 1800000
DATA
}

resource "aws_security_group" "mq" {
  name        = local.security_group_name
  description = "Allow access to the broker"
  vpc_id      = var.vpc_id

  ingress {
    from_port   = 5671
    to_port     = 5671
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}
