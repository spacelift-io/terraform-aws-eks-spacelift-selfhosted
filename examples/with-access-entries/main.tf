module "spacelift_eks_selfhosted" {
  source = "../../"

  aws_region         = "us-east-1"
  server_domain      = "spacelift.example.com"
  rds_engine_version = "18.6"

  # Without this, whoever plans the module gets cluster admin.
  eks_enable_cluster_creator_admin_permissions = false

  eks_access_entries = {
    # Full access to the cluster, for the role that installs the Helm charts.
    deployer = {
      principal_arn = "arn:aws:iam::123456789012:role/helm-chart-deployer"
      policy_associations = {
        cluster_admin = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSClusterAdminPolicy"
          access_scope = { type = "cluster" }
        }
      }
    }

    # Read-only access to the Spacelift namespace, for people on call.
    on_call = {
      principal_arn = "arn:aws:iam::123456789012:role/on-call"
      policy_associations = {
        view_spacelift = {
          policy_arn   = "arn:aws:eks::aws:cluster-access-policy/AmazonEKSViewPolicy"
          access_scope = { type = "namespace", namespaces = ["spacelift"] }
        }
      }
    }
  }
}
