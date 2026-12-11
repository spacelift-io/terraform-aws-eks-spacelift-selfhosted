# With Access Entries Example

This example deploys Spacelift Self-Hosted on EKS and spells out who can use the Kubernetes API of the cluster.

An [EKS access entry](https://docs.aws.amazon.com/eks/latest/userguide/access-entries.html) maps an IAM role or user to permissions inside the cluster. Any IAM principal that can call `eks:DescribeCluster` is able to run `aws eks update-kubeconfig`, but the API server turns it away with `Unauthorized` unless there is an access entry for it (or a mapping in the older `aws-auth` ConfigMap). The entry is what lets `kubectl` and `helm` work, and its policies decide how much they can do.

## Why you'd want this

By default the module gives cluster admin to the identity that plans it. That works when one person or one role always runs the module. It gets in the way when:

- plan and apply run as different roles: the admin entry goes to the planning role, which is usually the less trusted one;
- several people run the module: the entry is replaced every time someone else applies;
- you already manage an access entry for that principal somewhere else: AWS allows one entry per principal, so the apply fails.

Setting `eks_enable_cluster_creator_admin_permissions = false` turns that entry off, and `eks_access_entries` lists the ones you want.

> [!WARNING]
> With `eks_enable_cluster_creator_admin_permissions = false` and no `eks_access_entries`, nobody has Kubernetes access until an access entry is added. The module itself keeps working, because it only uses the AWS API.

## Usage

See [main.tf](main.tf). It creates two entries:

- `deployer`: cluster admin for the role that installs the Helm charts.
- `on_call`: read-only access to the `spacelift` namespace.

Each entry takes one `principal_arn` and any number of `policy_associations`. A policy association pairs an EKS access policy with a scope, which is either the whole `cluster` or a list of `namespaces`.

| Policy                        | What it allows                                                                       |
| ----------------------------- | ------------------------------------------------------------------------------------ |
| `AmazonEKSClusterAdminPolicy` | Everything, like `cluster-admin`.                                                    |
| `AmazonEKSAdminPolicy`        | Most resources, including roles and role bindings. Meant to be scoped to namespaces. |
| `AmazonEKSEditPolicy`         | Read and write most resources, without roles and role bindings.                      |
| `AmazonEKSViewPolicy`         | Read most resources, without secrets.                                                |

Their ARNs have the form `arn:aws:eks::aws:cluster-access-policy/<name>`. Run `aws eks list-access-policies` for the full list.

If the built-in policies don't fit, set `kubernetes_groups` on the entry and bind those groups with your own `Role` and `RoleBinding` resources.

## Connecting to the cluster

Once the entries exist, a principal that has one connects the usual way:

```shell
aws eks update-kubeconfig --name <cluster-name> --region us-east-1
kubectl get pods --namespace spacelift
```
