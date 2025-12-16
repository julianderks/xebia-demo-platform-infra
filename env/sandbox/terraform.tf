terraform {
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 7.13.0"
    }
  }
  backend "gcs" {
    bucket = "sng-tf-state-sandbox"
    prefix = "terraform/state-xebia-demo"
  }
  required_version = ">= 1.12"
}

provider "google" {
  region  = var.region
  project = var.project_id
}
