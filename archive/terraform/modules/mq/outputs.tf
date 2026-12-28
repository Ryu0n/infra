output "mq_broker_id" {
  description = "The ID of the MQ broker"
  value       = aws_mq_broker.this.id
}

output "mq_broker_arn" {
  description = "The ARN of the MQ broker"
  value       = aws_mq_broker.this.arn
}

output "mq_broker_name" {
  description = "The name of the MQ broker"
  value       = aws_mq_broker.this.broker_name
}

output "mq_broker_engine_type" {
  description = "The engine type of the MQ broker"
  value       = aws_mq_broker.this.engine_type
}

output "mq_broker_engine_version" {
  description = "The engine version of the MQ broker"
  value       = aws_mq_broker.this.engine_version
}

output "mq_broker_host_instance_type" {
  description = "The instance type of the MQ broker"
  value       = aws_mq_broker.this.host_instance_type
}

output "mq_broker_security_groups" {
  description = "The security groups assigned to the MQ broker"
  value       = aws_mq_broker.this.security_groups
}

output "mq_broker_instances" {
  description = "The instances assigned to the MQ broker"
  value       = aws_mq_broker.this.instances
}

output "mq_broker_userinfo" {
  description = "The user info for the MQ broker"
  value = jsonencode([for u in aws_mq_broker.this.user : {
    username = u.username
    password = u.password
  }])
  sensitive = true
}

output "mq_rabbit_configuration_id" {
  description = "The ID of the MQ configuration"
  value       = aws_mq_configuration.rabbit.id
}

output "mq_rabbit_configuration_revision" {
  description = "The latest revision of the MQ configuration"
  value       = aws_mq_configuration.rabbit.latest_revision
}

output "mq_rabbit_configuration_arn" {
  description = "The ARN of the MQ configuration"
  value       = aws_mq_configuration.rabbit.arn
}

output "security_group_id" {
  description = "The ID of the security group assigned to the MQ broker"
  value       = aws_security_group.mq.id
}
