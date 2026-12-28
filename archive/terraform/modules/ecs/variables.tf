variable "cluster_name" {
  description = "The name of the ECS cluster"
  type        = string
}

variable "default_capacity_provider_strategy" {
  description = "The default capacity provider strategy for the ECS cluster"
  type = map(object({
    weight = optional(number)
    base   = optional(number)
  }))
  default = {
    FARGATE_SPOT = {
      weight = 2
    }
    FARGATE = {
      weight = 1
    }
  }
}

variable "services" {
  description = "A map of ECS services to create"
  type = map(object({
    create         = optional(bool)
    create_service = optional(bool)
    tags           = optional(map(string))

    # Service
    ignore_task_definition_changes = optional(bool)
    alarms = optional(object({
      alarm_names = list(string)
      enable      = optional(bool)
      rollback    = optional(bool)
    }))
  }))
  default = {}
}

variable "definitions" {
  description = "A list of ECS task definitions to create"
  type = list(object({
    family = string
    cpu    = number
    memory = number
    container_definitions = list(object({
      name      = string
      image     = string
      essential = optional(bool)
      logConfiguration = optional(object({
        logDriver = string
        options   = map(string)
      }))
    }))
    runtime_platform = object({
      operating_system_family = optional(string)
      cpu_architecture        = string
    })
  }))
  default = []
}

variable "tags" {
  description = "A map of tags to add to all resources"
  type        = map(string)
  default     = {}
}
