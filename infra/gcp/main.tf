# GCP Infrastructure for yyan.io
# This configuration manages all GCP resources independently

# ============================================================================
# GCP APIs
# ============================================================================

# Query current GCP project information
data "google_project" "current" {
  project_id = var.project_id
}

# Enable Cloud Resource Manager API
resource "google_project_service" "cloudresourcemanager" {
  project            = var.project_id
  service            = "cloudresourcemanager.googleapis.com"
  disable_on_destroy = false
}

# Enable Service Usage API
resource "google_project_service" "serviceusage" {
  project            = var.project_id
  service            = "serviceusage.googleapis.com"
  disable_on_destroy = false
}

# Enable Artifact Registry API
resource "google_project_service" "artifactregistry" {
  project            = var.project_id
  service            = "artifactregistry.googleapis.com"
  disable_on_destroy = false
  depends_on         = [google_project_service.serviceusage]
}

# Enable Cloud Run API
resource "google_project_service" "run" {
  project            = var.project_id
  service            = "run.googleapis.com"
  disable_on_destroy = false
  depends_on         = [google_project_service.serviceusage]
}

# Enable Compute Engine API (for Load Balancer)
resource "google_project_service" "compute" {
  project            = var.project_id
  service            = "compute.googleapis.com"
  disable_on_destroy = false
  depends_on         = [google_project_service.serviceusage]
}
