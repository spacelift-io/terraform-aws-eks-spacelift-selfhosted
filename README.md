# ☁️ Terraform module for Spacelift on Elastic Kubernetes Service

> [!IMPORTANT]
> ## Upgrading to v4.0.0 - standalone scheduler removed
>
> The cron scheduler runs inside the drain: the module no longer creates the
> scheduler IAM role/service-account wiring, and the `spacelift-self-hosted` Helm
> chart no longer deploys the scheduler Deployment. **Requires Self-Hosted v6.4.0
> or newer**, the first release whose drain always runs the cron scheduler.
> Nothing has to be configured for it - the generated `spacelift-drain` secret
> carries no scheduler key at all.

---

This module creates the base infrastructure for a self-hosted Spacelift instance running on AWS EKS. The module is intended to be used alongside the EKS getting started guide in our documentation.

**Please note:** this module is intended as an example of how to quickly deploy Spacelift to EKS, and should not be used as an example of best-practices for deploying EKS clusters.

The module is available on both the [Terraform registry](https://registry.terraform.io/modules/spacelift-io/eks-spacelift-selfhosted/aws/latest) and the [OpenTofu registry](https://search.opentofu.org/module/spacelift-io/eks-spacelift-selfhosted/aws/latest).

## State storage

Check out the [Terraform](https://developer.hashicorp.com/terraform/language/backend) or the [OpenTofu](https://opentofu.org/docs/language/settings/backends/configuration/) backend documentation for more information on how to configure the state storage.

> ⚠️ Do **not** import the state into Spacelift after the installation: that would cause circular dependencies, and in case you accidentally break the Spacelift installation, you wouldn't be able to fix it.

## ✨ Usage

```hcl
provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      "app"         = "spacelift-selfhosted"
      "environment" = "production"
    }
  }
}

module "spacelift" {
  source  = "spacelift-io/eks-spacelift-selfhosted/aws"
  version = "~> 4.6"

  aws_region    = var.aws_region
  server_domain = var.server_domain

  eks_cluster_version = "1.35" # Kubernetes version
  rds_engine_version  = "18.6" # Postgres version
}
```

<details>
<summary><b>☸️ How the Kubernetes version is chosen and upgraded</b></summary>

There are two ways to handle the Kubernetes version of the cluster:

- **Pin it yourself**: set `eks_cluster_version`, like the example above. The cluster stays on that version until you change the value.
- **Let AWS pick it**: leave `eks_cluster_version` out. The cluster is created on the latest version available at that time, and the module doesn't upgrade it afterwards.

Either way, AWS upgrades a cluster on its own once its version reaches the end of support. How long that takes depends on `eks_upgrade_policy`:

| `support_type` | Support window | What it means                                             |
| -------------- | -------------- | --------------------------------------------------------- |
| `STANDARD`     | 14 months      | More frequent upgrades, so you get the latest bugfixes.   |
| `EXTENDED`     | 26 months      | Fewer upgrades, but AWS charges extra for the added time. |

We recommend that if you choose to leave `eks_cluster_version` out then set `eks_upgrade_policy` to `STANDARD` so you get more frequent upgrades and the latest features:

```hcl
  eks_upgrade_policy = {
    support_type = "STANDARD"
  }
```

For more information, see the [EKS cluster upgrades best practices](https://docs.aws.amazon.com/eks/latest/best-practices/cluster-upgrades.html).

</details>

<details>
<summary><b>🔐 IAM permissions needed to deploy the module</b></summary>

To deploy this module, you'll need AWS credentials with the appropriate IAM permissions. A comprehensive IAM policy document with all required permissions is provided in [terraform-deployment-iam-policy.json](terraform-deployment-iam-policy.json). This policy includes permissions for:

- EKS cluster and node group management
- VPC and networking resources (subnets, route tables, security groups, NAT gateways, etc.)
- RDS Aurora database management
- S3 bucket management for storing Spacelift data
- ECR repository management for container images (only needed with `create_container_registry = true`, the default)
- KMS key management for encryption
- IAM role and policy management
- CloudWatch logs management
- Load balancer management
- Auto Scaling groups for EKS node groups

You can attach this policy to the IAM user or role that will be used to deploy the infrastructure.

</details>

> [!TIP]
> Planning a PostgreSQL upgrade? See the [RDS Upgrade Guide](https://github.com/spacelift-io/terraform-aws-spacelift-selfhosted/blob/main/docs/rds-upgrade-guide.md) for minor and major version upgrade instructions.

## Examples

The [examples](examples) directory has a full configuration for each of these setups:

| Example                                                     | What it shows                                                                                     |
| ----------------------------------------------------------- | ------------------------------------------------------------------------------------------------- |
| [basic-example](examples/basic-example)                     | The smallest working configuration.                                                               |
| [without-auto-mode](examples/without-auto-mode)             | Managed node groups instead of EKS Auto Mode.                                                     |
| [with-flows](examples/with-flows)                           | [Spacelift Flows](https://docs.spacelift.io/flows/introduction) next to Spacelift.                |
| [with-vcs-gateway](examples/with-vcs-gateway)               | The [VCS Gateway](https://docs.spacelift.io/concepts/vcs-agent-pools.html) for remote VCS agents. |
| [with-access-entries](examples/with-access-entries)         | Choosing who gets access to the Kubernetes API of the cluster.                                    |
| [with-rds-iam-auth](examples/with-rds-iam-auth)             | Passwordless database authentication with IAM tokens.                                             |
| [with-existing-vpc](examples/with-existing-vpc)             | A VPC you bring yourself, with the cluster still created by the module.                           |
| [with-spacelift-registry](examples/with-spacelift-registry) | Pulling the images from `oci.spacelift.io`, without ECR repositories.                             |
| [with-external-workers](examples/with-external-workers)     | An MQTT broker domain for workers outside the cluster (deprecated).                               |
| [byo-eks-cluster](examples/byo-eks-cluster)                 | Spacelift on an EKS cluster you already have.                                                     |

## 🚀 Release

To release a new version of the module, just create a new release with an appropriate tag in GitHub releases.
