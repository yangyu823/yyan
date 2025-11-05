# Cloud Run service for helloworld component
resource "google_cloud_run_v2_service" "helloworld" {
  name     = "helloworld"
  location = var.region
  ingress  = "INGRESS_TRAFFIC_INTERNAL_LOAD_BALANCER"

  template {
    containers {
      image = var.helloworld_image

      ports {
        container_port = 8080
      }

      resources {
        limits = {
          cpu    = "1"
          memory = "512Mi"
        }
      }

      # Health check endpoint
      startup_probe {
        http_get {
          path = "/"
          port = 8080
        }
        initial_delay_seconds = 0
        timeout_seconds       = 1
        period_seconds        = 3
        failure_threshold     = 3
      }

      liveness_probe {
        http_get {
          path = "/"
          port = 8080
        }
        initial_delay_seconds = 0
        timeout_seconds       = 1
        period_seconds        = 10
        failure_threshold     = 3
      }
    }

    scaling {
      min_instance_count = 0
      max_instance_count = 10
    }
  }

  traffic {
    type    = "TRAFFIC_TARGET_ALLOCATION_TYPE_LATEST"
    percent = 100
  }

  depends_on = [google_project_service.run]
}

# Allow unauthenticated access (since it's behind Load Balancer)
resource "google_cloud_run_service_iam_member" "helloworld_noauth" {
  service  = google_cloud_run_v2_service.helloworld.name
  location = google_cloud_run_v2_service.helloworld.location
  role     = "roles/run.invoker"
  member   = "allUsers"
}
