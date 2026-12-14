provider "google" {
  project = var.project_id
  region  = var.region
  zone    = var.zone
}
resource "google_compute_instance" "free_vm" {
  name         = "free-tier-vm"
  machine_type = "e2-micro"

  boot_disk {
    initialize_params {
      image = "debian-cloud/debian-12"
      size  = 30
      type  = "pd-standard"
    }
  }

  network_interface {
    network = "default"
    access_config {} # ephemeral public IP
  }
}
module "bucket" {
  source  = "terraform-google-modules/cloud-storage/google//modules/simple_bucket"
  version = "~> 12.4"

  name       = "pijush-bucket-gen09-366121028345"
  project_id = "project-2dadfd71-b08e-4164-b79"
  location   = "us-east1"
  iam_members = [{
    role   = "roles/storage.objectViewer"
    member = "serviceAccount:terraform-sa@project-2dadfd71-b08e-4164-b79.iam.gserviceaccount.com"
  }]
}
module "postgres" {
  source  = "terraform-google-modules/sql-db/google//modules/postgresql"
  version = "~> 26.0" # check the registry for the latest

  name             = "pijush-pg-gen09"
  project_id       = "project-2dadfd71-b08e-4164-b79"
  region           = "us-east1"
  database_version = "POSTGRES_15"
  tier             = "db-f1-micro"

  deletion_protection = false # set true for anything real

  db_name = "appdb"
  user_name = "appuser"
  # user_password is generated if omitted; read it from the module output
  # or store it in Secret Manager rather than hardcoding it
}


