module "api_gateway" {
  source  = "terraform-aws-modules/apigateway-v2/aws"
  version = "5.4.1"

  name   = var.api_name
  routes = var.routes

  hosted_zone_name = var.hosted_zone_name
  domain_name      = var.domain_name

#   stage_access_log_settings = var.create_log_group == false ? {
#     create_log_group = var.create_log_group
#     destination_arn = null
#     format          = null
#   } : null

  tags = var.tags

  cors_configuration = var.cors_configuration
}

resource "aws_lambda_permission" "api_gateway_invoke" {
  count         = length(var.lambda_function_names) > 0 ? length(var.lambda_function_names) : 0
  statement_id  = "AllowAPIGatewayInvoke-${var.lambda_function_names[count.index]}"
  action        = "lambda:InvokeFunction"
  function_name = var.lambda_function_names[count.index]
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${module.api_gateway.api_execution_arn}/*/*"
}