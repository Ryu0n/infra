variable "task_defs" {
  description = "Map of ECS task definitions"
  type = map(object({
    task_role_arn            = string
    execution_role_arn       = string
    network_mode             = string
    cpu                      = string
    memory                   = string
    requires_compatibilities = list(string)
    container_definitions    = any
  }))
}
