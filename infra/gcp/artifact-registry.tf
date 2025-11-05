# Artifact Registry repository for storing Docker images

# resource "google_artifact_registry_repository" "docker_repo" {
#   location      = var.region
#   repository_id = "yyan-components"
#   description   = "Docker repository for yyan.io components"
#   format        = "DOCKER"
#
#   # No cleanup policy - keep all images permanently
#   # Cost is negligible (~$0.10/GB/month) and allows easy rollback to any version
#
#   # Prevent accidental deletion of repository and all images
#   lifecycle {
#     prevent_destroy = true
#   }
#
#   depends_on = [google_project_service.artifactregistry]
# }
