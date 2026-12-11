# With Spacelift Registry Example

This example deploys Spacelift Self-Hosted on EKS without ECR repositories. The services pull their images from `oci.spacelift.io` instead.

> [!NOTE]
> We recommend pulling the images from `oci.spacelift.io`. Starting with Self-Hosted v8.0.0, releases no longer include the image archives, so the images are only available from `oci.spacelift.io`. To keep them in your own registry, mirror them from there.

By default the module creates private ECR repositories, and you push the Spacelift images into them. To pull the images from another registry instead, for example `oci.spacelift.io`, turn the repositories off:

```hcl
  create_container_registry           = false
  spacelift_registry_pull_secret_name = "spacelift-registry"
```

See [main.tf](main.tf) for the full module call.

With `create_container_registry = false`:

- the module creates no ECR repositories, and the `ecr_*` outputs are null;
- the `shell` output has no `PRIVATE_ECR_LOGIN_URL`, `BACKEND_IMAGE`, `LAUNCHER_IMAGE` or `FLOWS_*_IMAGE`;
- the `kubernetes_secrets` output has no `LAUNCHER_IMAGE` or `LAUNCHER_IMAGE_TAG`;
- the `helm_values` output has no `shared.image` from ECR.

Set `spacelift_registry_pull_secret_name` to pull the backend and launcher images from `oci.spacelift.io`. The `helm_values` output then references that pull secret (`shared.imagePullSecrets`) and enables the launcher image (`shared.launcherImage.enabled`). It sets no image tag, so the images follow the version of the Helm chart. These keys need Helm chart 7.1.0 or newer. The variable doesn't depend on `create_container_registry`, but you usually set both together.

Create the pull secret yourself, in the namespace you install Spacelift to, with the registry credentials that come with your license. The module never sees the credentials, it only puts the secret name in `helm_values`:

```shell
kubectl create secret docker-registry spacelift-registry \
  --namespace spacelift \
  --docker-server=oci.spacelift.io \
  --docker-username=<registry username> \
  --docker-password=<registry password>
```

With `create_container_registry = false` and no `spacelift_registry_pull_secret_name`, `helm_values` sets no image. To pull from another registry, for example your own mirror, set `shared.backendImage` and `shared.launcherImage` in your Helm values.

The ECR permissions in [terraform-deployment-iam-policy.json](../../terraform-deployment-iam-policy.json) (the `ECRRepositoryManagement` statement) are not needed in this case.

## Switch an existing installation

On an existing installation, turning the flag off removes the ECR repositories from the module. Follow [Switch an existing installation to another registry](https://github.com/spacelift-io/terraform-aws-spacelift-selfhosted#switch-an-existing-installation-to-another-registry) in the AWS base module README, it explains how to keep the repositories or delete them. Two things are different on EKS:

- point the services at the images in the new registry in your Helm values;
- the repositories are one module level deeper, so the command to keep them is:

  ```shell
  tofu state rm 'module.spacelift.module.spacelift.module.ecr[0]'
  ```

  Replace the first `spacelift` with the name of your module block, and `tofu` with `terraform` if you use Terraform.

If you delete the repositories with `ecr_force_delete`, keep the `ECRRepositoryManagement` statement until that apply is done.

> [!WARNING]
> If you set the flag to `false` without one of these steps, the apply fails with `RepositoryNotEmptyException`, and so does every apply after it.
