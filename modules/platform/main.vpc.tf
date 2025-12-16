
# Static Public IP for INGRESS (Via Ingress NGINX)
resource "google_compute_address" "ingress_ip" {
  name         = "ingress-ext-ip-${var.environment}"
  ip_version   = "IPV4"
  address_type = "EXTERNAL"
  network_tier = "PREMIUM"
}

# Static Public IP for EGRESS (Through NAT)
resource "google_compute_address" "egress_ip" {
  name   = "egress-ext-ip-${var.environment}"
  region = var.region
}

# The VPC Network
module "gcp-network" {
  source  = "terraform-google-modules/network/google"
  version = "~> 13.0.0"

  project_id                      = var.project_id
  network_name                    = "vpc-${var.environment}"
  auto_create_subnetworks         = false
  routing_mode                    = "REGIONAL"
  bgp_best_path_selection_mode    = "STANDARD"
  bgp_always_compare_med          = false

  subnets = [
    {
      subnet_name           = local.subnetwork_name
      subnet_ip             = var.subnet_ip_cidr
      subnet_region         = var.region
      subnet_private_access = "true"
      stack_type            = "IPV4_ONLY"
    },
    {
      subnet_name   = "l7-proxy-subnet-ew4"
      subnet_ip     = "10.129.0.0/23"
      subnet_region = var.region
      role          = "ACTIVE"
      purpose       = "REGIONAL_MANAGED_PROXY"
    }
  ]

  secondary_ranges = {
    (local.subnetwork_name) = [
      {
        range_name    = local.ip_range_pods_name
        ip_cidr_range = var.ip_cidr_range_pods
      },
      {
        range_name    = local.ip_range_services_name
        ip_cidr_range = var.ip_cidr_range_services
      },
    ]
  }

  ingress_rules = [
    {
      name          = "allow-http"
      description   = "Allow http communication"
      priority      = 1000
      source_ranges = [var.ip_cidr_range_pods]
      target_tags   = ["http-server"]
      allow         = [{ protocol = "tcp", ports = ["80"] }]
    },
    {
      name          = "allow-https"
      description   = "Allow https communication"
      priority      = 1000
      source_ranges = [var.ip_cidr_range_pods]
      target_tags   = ["https-server"]
      allow         = [{ protocol = "tcp", ports = ["443"] }]
    },
    {
      name          = "default-allow-icmp"
      description   = "Allow icmp communication from anywhere"
      priority      = 65534
      source_ranges = ["0.0.0.0/0"]
      allow         = [{ protocol = "icmp" }]
    },
    {
      name          = "default-allow-ssh"
      description   = "Allow ssh communication"
      priority      = 65534
      source_ranges = ["35.235.0.0/16"]
      allow         = [{ protocol = "tcp", ports = ["22"] }]
    }
  ]

}




# Enable egress from ALL subnets in VPC via NAT
module "cloud_router" {
  source  = "terraform-google-modules/cloud-router/google"
  version = "~> 8.0.0"

  project_id = var.project_id
  name       = "nat-router-${var.environment}"
  network    = module.gcp-network.network_name
  region     = var.region

  nats = [{
    name                               = "nat-gateway-${var.environment}"
    source_subnetwork_ip_ranges_to_nat = "ALL_SUBNETWORKS_ALL_IP_RANGES"
    nat_ips                            = [google_compute_address.egress_ip.self_link]
  }]

  depends_on = [time_sleep.wait_for_enabled_apis]

}

# Set up service networking to allow GCP services to use private IP to communicate
resource "google_compute_global_address" "private_ip_address" {
  name          = "google-managed-services"
  purpose       = "VPC_PEERING"
  address_type  = "INTERNAL"
  prefix_length = 16
  network       = module.gcp-network.network_id

  depends_on = [time_sleep.wait_for_enabled_apis]

}

# Using google-beta provider as normal provider would throw an error upon terraform destroy
# https://github.com/hashicorp/terraform-provider-google/issues/16275#issuecomment-1825752152
resource "google_service_networking_connection" "default" {
  network                 = module.gcp-network.network_id
  service                 = "servicenetworking.googleapis.com"
  deletion_policy         = "ABANDON"
  reserved_peering_ranges = [google_compute_global_address.private_ip_address.name]
  depends_on              = [time_sleep.wait_for_enabled_apis]
}

resource "google_compute_network_peering_routes_config" "peering_routes" {
  peering              = google_service_networking_connection.default.peering
  network              = module.gcp-network.network_name
  import_custom_routes = true
  export_custom_routes = true

  depends_on = [time_sleep.wait_for_enabled_apis]
}
