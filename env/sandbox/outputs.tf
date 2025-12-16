output "csql_private_ip_address" {
  value       = module.platform.csql_private_ip_address
  description = "Private IP address assigned to the cloudSQL instance"
}

output "egress_external_ip_address" {
  value       = module.platform.egress_external_ip_address
  description = "External IP address used for egress from subnets in VPC"
}

output "ingress_external_ip_address" {
  value       = module.platform.ingress_external_ip_address
  description = "External IP address used for ingress into the GKE cluster"
}

output "gke_cluster_name" {
  value       = module.platform.gke_cluster_name
  description = "Name of the GKE cluster"
}

output "gke_cluster_endpoint" {
  value       = module.platform.gke_cluster_endpoint
  description = "Endpoint for the GKE cluster"
  sensitive   = true
}

output "network_name" {
  value       = module.platform.network_name
  description = "Name of the VPC network"
}

output "wif_provider" {
  value       = module.platform.wif_provider
  description = "Workload Identity Federation provider for GitHub Actions"
}

output "wif_service_account" {
  value       = module.platform.wif_service_account
  description = "Service account email for GitHub Actions"
}
