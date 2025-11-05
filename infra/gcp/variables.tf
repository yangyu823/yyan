variable "project_id" {
  description = "GCP Project ID"
  type        = string
  default     = "totemic-fact-471204-s2"
}

variable "region" {
  description = "GCP region for resources"
  type        = string
  default     = "us-central1"
}

variable "helloworld_image" {
  description = "Docker image for helloworld component"
  type        = string
  default     = "us-central1-docker.pkg.dev/totemic-fact-471204-s2/yyan-components/helloworld:latest"
}
