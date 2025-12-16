locals {
  subnetwork_name        = "subnet-${var.environment}"
  ip_range_pods_name     = "ip-range-pods-${var.environment}"
  ip_range_services_name = "ip-range-svc-${var.environment}"
}
