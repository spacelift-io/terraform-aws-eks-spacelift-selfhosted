module "spacelift_eks_selfhosted" {
  source = "../../"

  aws_region         = "us-east-1"
  server_domain      = "spacelift.example.com"
  rds_engine_version = "18.6"

  create_container_registry = false

  # The Kubernetes secret with your oci.spacelift.io credentials. You create it yourself, see the README.
  spacelift_registry_pull_secret_name = "spacelift-registry"
}
