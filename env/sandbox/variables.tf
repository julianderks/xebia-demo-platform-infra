variable "project_id" {
  description = "The GCP project ID"
  type        = string
}

variable "environment" {
  description = "Environment name (e.g., sandbox, dev, prod)"
  type        = string
}

variable "region" {
  description = "GCP region for resources"
  type        = string
}

variable "zone" {
  description = "GCP zone for zonal resources"
  type        = string
}

variable "ip_cidr_range_pods" {
  description = "CIDR range for GKE pods"
  type        = string
  default     = "10.100.0.0/14"
}

variable "ip_cidr_range_services" {
  description = "CIDR range for GKE services"
  type        = string
  default     = "10.104.0.0/20"
}

variable "authorized_networks" {
  description = "List of authorized networks for GKE master and CloudSQL"
  type = list(object({
    name     = string
    ip_value = string
  }))
  default = []
}

variable "project_iam_bindings" {
  description = "IAM bindings for the project"
  type        = map(list(string))
  default     = {}
}

variable "gke_node_machine_type" {
  description = "Machine type for GKE node pool"
  type        = string
  default     = "n1-standard-4"
}

variable "gke_min_node_count" {
  description = "Minimum number of nodes in GKE node pool"
  type        = number
  default     = 1
}

variable "gke_max_node_count" {
  description = "Maximum number of nodes in GKE node pool"
  type        = number
  default     = 2
}

variable "gke_master_ipv4_cidr_block" {
  description = "CIDR block for GKE master"
  type        = string
  default     = "10.120.0.0/28"
}

variable "subnet_ip_cidr" {
  description = "CIDR range for the main subnet"
  type        = string
  default     = "10.164.0.0/20"
}

variable "csql_tier" {
  description = "CloudSQL instance tier"
  type        = string
  default     = "db-custom-1-3840"
}

variable "csql_disk_size" {
  description = "CloudSQL disk size in GB"
  type        = number
  default     = 20
}

variable "csql_deletion_protection" {
  description = "Enable deletion protection for CloudSQL"
  type        = bool
  default     = true
}

variable "activate_apis" {
  description = "List of APIs to activate on the project"
  type        = list(string)
  default = [
    "sqladmin.googleapis.com",
    "secretmanager.googleapis.com",
    "compute.googleapis.com",
    "servicenetworking.googleapis.com",
    "container.googleapis.com",
    "iam.googleapis.com",
    "cloudresourcemanager.googleapis.com",
    "artifactregistry.googleapis.com",
  ]
}

variable "gar_repositories" {
  description = "List of Artifact Registry repository names"
  type        = list(string)
  default     = ["applications", "helm"]
}

variable "github_repos" {
  description = "List of GitHub repositories allowed to authenticate via Workload Identity Federation (format: owner/repo)"
  type        = list(string)
  default     = []
}

variable "github_owner" {
  description = "GitHub organization or user that owns the repositories"
  type        = string
  default     = ""
}
