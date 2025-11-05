# Serverless NEG (Network Endpoint Group) for Cloud Run
resource "google_compute_region_network_endpoint_group" "helloworld_neg" {
  name                  = "helloworld-neg"
  network_endpoint_type = "SERVERLESS"
  region                = var.region

  cloud_run {
    service = google_cloud_run_v2_service.helloworld.name
  }
}

# Backend service for Cloud Run
resource "google_compute_backend_service" "helloworld_backend" {
  name                  = "helloworld-backend"
  protocol              = "HTTP"
  port_name             = "http"
  timeout_sec           = 30
  enable_cdn            = false
  load_balancing_scheme = "EXTERNAL_MANAGED"

  backend {
    group = google_compute_region_network_endpoint_group.helloworld_neg.id
  }

  log_config {
    enable      = true
    sample_rate = 1.0
  }

  depends_on = [google_project_service.compute]
}

# Default backend (404 page or landing page in the future)
resource "google_compute_backend_service" "default_backend" {
  name                  = "default-backend"
  protocol              = "HTTP"
  port_name             = "http"
  timeout_sec           = 30
  enable_cdn            = false
  load_balancing_scheme = "EXTERNAL_MANAGED"

  # For now, use helloworld as default
  backend {
    group = google_compute_region_network_endpoint_group.helloworld_neg.id
  }
}

# URL Map - route /helloworld to helloworld backend
resource "google_compute_url_map" "url_map" {
  name            = "yyan-url-map"
  default_service = google_compute_backend_service.default_backend.id

  host_rule {
    hosts        = ["yyan.io", "www.yyan.io"]
    path_matcher = "yyan-paths"
  }

  path_matcher {
    name            = "yyan-paths"
    default_service = google_compute_backend_service.default_backend.id

    path_rule {
      paths   = ["/helloworld", "/helloworld/*"]
      service = google_compute_backend_service.helloworld_backend.id
    }
  }
}

# Managed SSL certificate for yyan.io
resource "google_compute_managed_ssl_certificate" "ssl_cert" {
  name = "yyan-ssl-cert"

  managed {
    domains = ["yyan.io", "www.yyan.io"]
  }

  lifecycle {
    create_before_destroy = true
  }
}

# HTTPS target proxy
resource "google_compute_target_https_proxy" "https_proxy" {
  name             = "yyan-https-proxy"
  url_map          = google_compute_url_map.url_map.id
  ssl_certificates = [google_compute_managed_ssl_certificate.ssl_cert.id]
}

# HTTP target proxy (redirect to HTTPS)
resource "google_compute_target_http_proxy" "http_proxy" {
  name    = "yyan-http-proxy"
  url_map = google_compute_url_map.url_map.id
}

# Global static IP address
resource "google_compute_global_address" "lb_ip" {
  name = "yyan-lb-ip"
}

# HTTPS forwarding rule
resource "google_compute_global_forwarding_rule" "https_forwarding_rule" {
  name                  = "yyan-https-forwarding-rule"
  target                = google_compute_target_https_proxy.https_proxy.id
  port_range            = "443"
  ip_address            = google_compute_global_address.lb_ip.address
  load_balancing_scheme = "EXTERNAL_MANAGED"
}

# HTTP forwarding rule (for HTTP to HTTPS redirect)
resource "google_compute_global_forwarding_rule" "http_forwarding_rule" {
  name                  = "yyan-http-forwarding-rule"
  target                = google_compute_target_http_proxy.http_proxy.id
  port_range            = "80"
  ip_address            = google_compute_global_address.lb_ip.address
  load_balancing_scheme = "EXTERNAL_MANAGED"
}
