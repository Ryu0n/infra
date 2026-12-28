output "api_arn" {
  description = "The ARN of the API Gateway"
  value       = module.api_gateway.api_arn
}

output "api_endpoint" {
  description = "The endpoint of the API Gateway"
  value       = module.api_gateway.api_endpoint
}

output "api_execution_arn" {
  description = "The execution ARN of the API Gateway"
  value       = module.api_gateway.api_execution_arn
}

output "routes" {
  description = "The routes of the API Gateway"
  value       = module.api_gateway.routes
}

output "integrations" {  
  description = "The integration details of the API Gateway"
  value       = module.api_gateway.integrations
}