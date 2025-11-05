variable "load_balancer_ip" {
  description = "GCP Load Balancer IP address (from GCP terraform output)"
  type        = string
  # Get this from: cd ../gcp && terraform output load_balancer_ip
}
