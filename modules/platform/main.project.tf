module "project-services" {
  source  = "terraform-google-modules/project-factory/google//modules/project_services"
  version = "~> 18.2.0"

  project_id    = var.project_id
  activate_apis = var.activate_apis

  disable_services_on_destroy = false
}

# Use a time_sleep resource to give enough time for new APIs to activate
resource "time_sleep" "wait_for_enabled_apis" {
  create_duration = "5m"
  triggers = {
    project_services_completion = join(",", module.project-services.enabled_apis)
  }
}

# Give existing users/sa/groups specific roles in given project
module "projects_iam_bindings" {
  source  = "terraform-google-modules/iam/google//modules/projects_iam"
  version = "~> 8.2.0"

  projects = [var.project_id]

  # Add roles without removing roles given outside of TF
  mode = "additive"

  bindings = var.project_iam_bindings

  depends_on = [time_sleep.wait_for_enabled_apis]
}
