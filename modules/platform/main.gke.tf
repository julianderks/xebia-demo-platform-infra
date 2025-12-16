# Create GKE cluster
resource "google_container_cluster" "primary" {
  name     = "gke-cluster-${var.environment}"
  location = var.zone
  project  = var.project_id

  addons_config {
    dns_cache_config { enabled = true }
    config_connector_config { enabled = true }
    gcs_fuse_csi_driver_config { enabled = true }
  }

  release_channel { channel = "REGULAR" }

  maintenance_policy {
    recurring_window {
      start_time = "1970-01-01T00:00:00Z"
      end_time   = "1970-01-01T04:00:00Z"
      recurrence = "FREQ=WEEKLY;BYDAY=MO,TU,WE,TH,FR,SA,SU"
    }
  }

  networking_mode = "VPC_NATIVE"
  network         = module.gcp-network.network_name
  subnetwork      = local.subnetwork_name

  ip_allocation_policy {
    stack_type                    = "IPV4"
    cluster_secondary_range_name  = local.ip_range_pods_name
    services_secondary_range_name = local.ip_range_services_name
  }

  private_cluster_config {
    enable_private_nodes    = true
    enable_private_endpoint = false
    master_ipv4_cidr_block  = var.gke_master_ipv4_cidr_block
  }

  master_authorized_networks_config {
    dynamic "cidr_blocks" {
      for_each = var.authorized_networks
      content {
        display_name = cidr_blocks.value.name
        cidr_block   = cidr_blocks.value.ip_value
      }
    }
  }

  monitoring_config {
    enable_components = ["SYSTEM_COMPONENTS", "STORAGE", "HPA", "POD", "DAEMONSET", "DEPLOYMENT", "STATEFULSET"]
    managed_prometheus { enabled = true }
  }

  logging_config {
    enable_components = ["SYSTEM_COMPONENTS", "WORKLOADS"]
  }

  workload_identity_config {
    workload_pool = "${var.project_id}.svc.id.goog"
  }

  # Remove the default node pool
  remove_default_node_pool = true
  initial_node_count       = 1

  deletion_protection = false
  depends_on          = [time_sleep.wait_for_enabled_apis]

}

# Create node pool(s)
resource "google_container_node_pool" "node_pools" {
  name     = "node-pool"
  location = google_container_cluster.primary.location
  cluster  = google_container_cluster.primary.name

  autoscaling {
    min_node_count = var.gke_min_node_count
    max_node_count = var.gke_max_node_count
  }

  node_config {
    machine_type = var.gke_node_machine_type
    metadata     = { disable-legacy-endpoints = "true" }
  }

  depends_on = [time_sleep.wait_for_enabled_apis]
}

module "service_accounts" {
  source  = "terraform-google-modules/service-accounts/google"
  version = "~> 4.4"

  project_id = var.project_id
  names      = ["gcp-ccn-sa", "argocd-repo-server-sa"]

  depends_on = [time_sleep.wait_for_enabled_apis]
}

# Shortcuts
locals {
  gcp_ccn_sa_member            = module.service_accounts.service_accounts_map["gcp-ccn-sa"].member
  argocd_repo_server_sa_member = module.service_accounts.service_accounts_map["argocd-repo-server-sa"].member
}

# IAM bindings on current project
resource "google_project_iam_member" "ccn_owner_current" {
  project = var.project_id
  role    = "roles/owner"
  member  = local.gcp_ccn_sa_member
}

resource "google_project_iam_member" "argocd_reader" {
  project = var.project_id
  role    = "roles/artifactregistry.reader"
  member  = local.argocd_repo_server_sa_member
}

# WIF Bindings
resource "google_service_account_iam_member" "ccn_wi_sa_level" {
  service_account_id = module.service_accounts.service_accounts_map["gcp-ccn-sa"].id
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[cnrm-system/cnrm-controller-manager]"
}

resource "google_service_account_iam_member" "argocd_wi_sa_level" {
  service_account_id = module.service_accounts.service_accounts_map["argocd-repo-server-sa"].id
  role               = "roles/iam.workloadIdentityUser"
  member             = "serviceAccount:${var.project_id}.svc.id.goog[argocd/argocd-repo-server]"
}