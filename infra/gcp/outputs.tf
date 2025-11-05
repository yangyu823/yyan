# Artifact Registry (orphan resource - not managed by Terraform)
output "artifact_registry_url" {
  description = "Artifact Registry repository URL"
  value       = "${var.region}-docker.pkg.dev/${var.project_id}/yyan-components"
}

# Cloud Run
output "helloworld_service_url" {
  description = "Cloud Run service URL for helloworld"
  value       = google_cloud_run_v2_service.helloworld.uri
}

output "helloworld_service_name" {
  description = "Cloud Run service name"
  value       = google_cloud_run_v2_service.helloworld.name
}

# Load Balancer
output "load_balancer_ip" {
  description = "Load Balancer IP address - use this for AWS Route53 configuration"
  value       = google_compute_global_address.lb_ip.address
}

output "ssl_certificate_domains" {
  description = "Managed SSL certificate domains"
  value       = google_compute_managed_ssl_certificate.ssl_cert.managed[0].domains
}

# Summary
output "deployment_summary" {
  description = "GCP deployment summary"
  value = <<-EOT

  ╔════════════════════════════════════════════════════════════════╗
  ║                GCP Infrastructure Deployed                     ║
  ╚════════════════════════════════════════════════════════════════╝

  📋 Load Balancer IP: ${google_compute_global_address.lb_ip.address}
  🔒 SSL Domains: ${join(", ", google_compute_managed_ssl_certificate.ssl_cert.managed[0].domains)}
  📦 Artifact Registry: ${var.region}-docker.pkg.dev/${var.project_id}/yyan-components
  ☁️  Cloud Run Service: ${google_cloud_run_v2_service.helloworld.uri}

  ⚠️  Next: Configure AWS Route53 with Load Balancer IP

  EOT
}
