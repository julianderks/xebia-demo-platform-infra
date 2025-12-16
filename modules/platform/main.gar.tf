# Create Artifact Registry for Docker images
resource "google_artifact_registry_repository" "this" {
  for_each   = toset(var.gar_repositories)
  depends_on = [time_sleep.wait_for_enabled_apis]

  location      = var.region
  repository_id = each.key
  description   = "Image registry for ${each.key}"
  format        = "DOCKER"
}
