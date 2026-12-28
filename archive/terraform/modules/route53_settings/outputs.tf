output "route53_zone_arn" {
  description = "The arn of route53 hosted zone"
  value       = aws_route53_zone.this.arn
}

output "route53_zone_id" {
  description = "The id of route53 hosted zone"
  value       = aws_route53_zone.this.zone_id
}

output "route53_zone_name_servers" {
  description = "The name servers of route53 hosted zone"
  value       = aws_route53_zone.this.name_servers
}

output "route53_zone_primary_name_server" {
  description = "The primary name server of route53 hosted zone"
  value       = aws_route53_zone.this.primary_name_server
}

output "acm_id" {
  description = "The id of acm"
  value       = aws_acm_certificate.this.id
}

output "acm_arn" {
  description = "The arn of acm"
  value       = aws_acm_certificate.this.arn
}

output "acm_domain_name" {
  description = "The domain name of acm"
  value       = aws_acm_certificate.this.domain_name
}

output "acm_status" {
  description = "The status of acm"
  value       = aws_acm_certificate.this.status
}
