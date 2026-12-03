module "gke_cluster" {
  source         = "github.com/g-surkis/tf-google-gke-cluster"
  GOOGLE_REGION  = var.GOOGLE_REGION
  GOOGLE_PROJECT = var.GOOGLE_PROJECT
  GKE_NUM_NODES  = 2
}

terraform {
  backend "gcs" {
    bucket = "week7_2"
    prefix = "terraform/flux"
  }
}

resource "local_sensitive_file" "kubeconfig" {
  filename = "${path.module}/kubeconfig"
  content  = <<-EOT
    apiVersion: v1
    kind: Config
    clusters:
    - name: gke
      cluster:
        server: ${module.gke_cluster.config_host}
        certificate-authority-data: ${base64encode(module.gke_cluster.config_ca)}
    users:
    - name: gke
      user:
        token: ${module.gke_cluster.config_token}
    contexts:
    - name: gke
      context:
        cluster: gke
        user: gke
    current-context: gke
  EOT
}

module "tls_private_key" {
  source    = "github.com/den-vasyliev/tf-hashicorp-tls-keys"
  algorithm = "ECDSA"
}

module "github_repository" {
  source                   = "github.com/den-vasyliev/tf-github-repository"
  github_owner             = var.GITHUB_OWNER
  github_token             = var.GITHUB_TOKEN
  repository_name          = var.FLUX_GITHUB_REPO
  public_key_openssh       = module.tls_private_key.public_key_openssh
  public_key_openssh_title = "flux"
  repository_visibility = "public"
}

module "flux_bootstrap" {
  source            = "github.com/den-vasyliev/tf-fluxcd-flux-bootstrap"
  github_repository = "${var.GITHUB_OWNER}/${var.FLUX_GITHUB_REPO}"
  private_key       = module.tls_private_key.private_key_pem
  config_path = local_sensitive_file.kubeconfig.filename
  github_token      = var.GITHUB_TOKEN
}