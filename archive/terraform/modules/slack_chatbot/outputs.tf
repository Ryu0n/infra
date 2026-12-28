output "chatbot_arn" {
  description = "The ARN of the Chatbot"
  value       = awscc_chatbot_slack_channel_configuration.this.arn
}
