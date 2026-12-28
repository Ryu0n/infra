variable "create_admin_group" {
  description = "Flag to create admin group"
  type        = bool
  default     = true
}

variable "create_developer_group" {
  description = "Flag to create developer group"
  type        = bool
  default     = true
}

variable "create_ai_group" {
  description = "Flag to create AI group"
  type        = bool
  default     = false
}

variable "create_llmops_group" {
  description = "Flag to create LLM Ops group"
  type        = bool
  default     = false
}

variable "developer_policy_name" {
  description = "The name of the developer policy"
  type        = string
  default     = "developer-policy"
}

variable "ai_policy_name" {
  description = "The name of the AI policy"
  type        = string
  default     = "ai-policy"
}

variable "llmops_policy_name" {
  description = "The name of the LLM Ops policy"
  type        = string
  default     = "llmops-policy"
}

variable "users_info" {
  description = "Map of users' information"
  type = map(object({
    groups = list(string)
  }))
}
