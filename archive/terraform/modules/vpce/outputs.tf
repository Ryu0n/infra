output "vpc_endpoint_ids" {
  description = "The IDs of the created VPC endpoints."
  value       = { for key, value in aws_vpc_endpoint.this : key => value.id }
}

output "vpc_endpoint_dns_entries" {
  description = "The DNS entries of the created VPC endpoints."
  value       = { for key, value in aws_vpc_endpoint.this : key => value.dns_entry }
}
