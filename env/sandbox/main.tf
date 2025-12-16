module "platform" {
  source = "../../modules/platform"

  project_id  = var.project_id
  environment = var.environment
  region      = var.region
  zone        = var.zone

  authorized_networks  = var.authorized_networks
  project_iam_bindings = var.project_iam_bindings

  # GKE settings
  gke_node_machine_type      = var.gke_node_machine_type
  gke_min_node_count         = var.gke_min_node_count
  gke_max_node_count         = var.gke_max_node_count
  gke_master_ipv4_cidr_block = var.gke_master_ipv4_cidr_block

  # Network settings
  subnet_ip_cidr         = var.subnet_ip_cidr
  ip_cidr_range_pods     = var.ip_cidr_range_pods
  ip_cidr_range_services = var.ip_cidr_range_services

  # CloudSQL settings
  csql_tier                = var.csql_tier
  csql_disk_size           = var.csql_disk_size
  csql_deletion_protection = var.csql_deletion_protection

  # APIs
  activate_apis = var.activate_apis

  # Artifact Registry
  gar_repositories = var.gar_repositories

  # GitHub Actions Workload Identity Federation
  github_repos  = var.github_repos
  github_owner  = var.github_owner
}
