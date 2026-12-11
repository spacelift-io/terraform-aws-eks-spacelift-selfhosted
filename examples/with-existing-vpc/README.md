# With Existing VPC Example

This example deploys Spacelift Self-Hosted on EKS into a VPC you bring yourself. The module still creates the EKS cluster, the database and everything else. Only the network comes from outside.

If you already have an EKS cluster as well, see the [byo-eks-cluster](../byo-eks-cluster) example.

## Usage

See [main.tf](main.tf). It creates a VPC with the `terraform-aws-modules/vpc/aws` module to stand in for yours, then hands it to the Spacelift module:

```hcl
  create_vpc         = false
  vpc_id             = module.vpc.vpc_id
  private_subnet_ids = module.vpc.private_subnets
  public_subnet_ids  = module.vpc.public_subnets

  rds_security_group_ids = [aws_security_group.database.id]
```

## What your VPC needs

- **DNS hostnames and DNS support** enabled. EKS requires both.
- **Private subnets with outbound internet access**, for example through a NAT gateway. The nodes and the database go there.
- **Subnet tags**, so EKS knows where to run workloads and place load balancers:

  | Subnets | Tags                                                                                 |
  | ------- | ------------------------------------------------------------------------------------ |
  | Private | `kubernetes.io/cluster/<cluster-name> = shared`, `kubernetes.io/role/internal-elb = 1` |
  | Public  | `kubernetes.io/cluster/<cluster-name> = shared`, `kubernetes.io/role/elb = 1`          |

  The tags carry the cluster name, so pick the name up front and pass the same value as `eks_cluster_name`.

- **A security group for the database**, passed as `rds_security_group_ids`. It can start out empty: the module adds the rule that lets the cluster nodes connect on port 5432.
