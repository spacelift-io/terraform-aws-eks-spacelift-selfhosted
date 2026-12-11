module "spacelift_eks_selfhosted" {
  source = "../../"

  aws_region         = "us-east-1"
  server_domain      = "spacelift.example.com"
  rds_engine_version = "18.6"

  # The Postgres user the services log in as. You create it yourself, see the README.
  rds_iam_auth = {
    db_username = "spacelift_iam"
  }
}
