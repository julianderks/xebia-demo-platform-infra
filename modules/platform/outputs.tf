output "csql_private_ip_address" {
  value       = google_sql_database_instance.main.private_ip_address
  description = "Private IP address assigned to the cloudSQL instance"
}

output "egress_external_ip_address" {
  value       = google_compute_address.egress_ip.address
  description = "External IP address used for egress from subnets in VPC"
}

output "ingress_external_ip_address" {
  value       = google_compute_address.ingress_ip.address
  description = "External IP address used for ingress into the GKE cluster"
}

output "gke_cluster_name" {
  value       = google_container_cluster.primary.name
  description = "Name of the GKE cluster"
}

output "gke_cluster_endpoint" {
  value       = google_container_cluster.primary.endpoint
  description = "Endpoint for the GKE cluster"
  sensitive   = true
}

output "network_name" {
  value       = module.gcp-network.network_name
  description = "Name of the VPC network"
}

output "wif_provider" {
  value       = google_iam_workload_identity_pool_provider.github.name
  description = "Workload Identity Federation provider for GitHub Actions"
}

output "wif_service_account" {
  value       = google_service_account.github_actions.email
  description = "Service account email for GitHub Actions"
}

output "network_id" {
  value       = module.gcp-network.network_id
  description = "ID of the VPC network"
}
