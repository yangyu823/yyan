# Route53 Outputs
output "hosted_zone_id" {
  description = "Route53 hosted zone ID for yyan.io"
  value       = data.aws_route53_zone.yyan.zone_id
}

output "hosted_zone_name_servers" {
  description = "Name servers for yyan.io"
  value       = data.aws_route53_zone.yyan.name_servers
}

output "yyan_root_fqdn" {
  description = "FQDN for yyan.io"
  value       = aws_route53_record.yyan_root.fqdn
}

output "yyan_www_fqdn" {
  description = "FQDN for www.yyan.io"
  value       = aws_route53_record.yyan_www.fqdn
}

# Summary
output "deployment_summary" {
  description = "AWS DNS deployment summary"
  value = <<-EOT

  ╔════════════════════════════════════════════════════════════════╗
  ║                AWS DNS Configuration Deployed                  ║
  ╚════════════════════════════════════════════════════════════════╝

  🌐 Domain: yyan.io, www.yyan.io
  📍 Pointing to: ${var.load_balancer_ip}
  🔗 Root FQDN: ${aws_route53_record.yyan_root.fqdn}
  🔗 WWW FQDN: ${aws_route53_record.yyan_www.fqdn}

  EOT
}
