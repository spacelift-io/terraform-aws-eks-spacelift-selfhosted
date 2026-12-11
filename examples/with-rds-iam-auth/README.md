# With RDS IAM Authentication Example

This example deploys Spacelift Self-Hosted on EKS with passwordless database authentication. The server, drain and VCS gateway log in to the database with short-lived IAM tokens instead of a password.

## Usage

See [main.tf](main.tf). `rds_iam_auth` is the only part specific to this setup:

```hcl
  rds_iam_auth = {
    db_username = "spacelift_iam"
  }
```

With it set, the module:

- gives the server, drain and VCS gateway roles `rds-db:connect` on that database user;
- puts a passwordless connection string for that user into the `kubernetes_secrets` output, in place of the master one.

Apply that output to the cluster as usual, and the services pick it up on restart.

## Create the database user

> [!IMPORTANT]
> The database user is not created for you, and no user is a member of the built-in `rds_iam` role by default.

Connected as the master user, run:

```sql
CREATE USER spacelift_iam;
GRANT rds_iam TO spacelift_iam;
GRANT spacelift TO spacelift_iam;
ALTER ROLE spacelift_iam SET role = 'spacelift';
```

- The `spacelift` grant makes the IAM user a member of the `spacelift` role that owns the database, so it can alter the schema as well as read and write rows.
- The `ALTER ROLE` line makes it act as `spacelift` on every connection, so tables created by later upgrades are owned by `spacelift`, same as with password authentication.
- If you changed `rds_username`, use that name instead of `spacelift`.

> [!WARNING]
> Don't grant `rds_iam` to the master user itself. It loses password authentication, and with it your break-glass access.

## With an external database

When `create_database` is `false`, the module can't look up the cluster, so pass its resource ID yourself:

```hcl
  rds_iam_auth = {
    db_username         = "spacelift_iam"
    cluster_resource_id = "cluster-ABCDEFGHIJKLMNOPQRSTUVWXYZ"
  }
```
