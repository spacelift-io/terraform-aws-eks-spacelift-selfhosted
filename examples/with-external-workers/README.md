# With External Workers Example

This example deploys Spacelift Self-Hosted on EKS with an MQTT broker domain that workers outside the cluster can reach.

> [!WARNING]
> MQTT worker communication is deprecated. Workers are moving to HTTP long-polling, available since Self-Hosted v6.4.0, and we recommend switching your worker pools by January 1, 2027. Poll-mode workers only need outbound HTTPS to your Spacelift server, so there is no MQTT domain to expose. The `mqtt_broker_*` variables will be removed in a future major version of this module.
>
> To switch, see [Worker communication](https://docs.spacelift.io/self-hosted/latest/concepts/worker-pools#worker-communication) in the docs. The setup below is only needed for workers that still use MQTT.

See [main.tf](main.tf). `mqtt_broker_domain` is the only part specific to this setup:

```hcl
  mqtt_broker_domain = "mqtt.spacelift.example.com"
```

> [!NOTE]
> If `mqtt_broker_domain` is not specified, it defaults to the internal Kubernetes service DNS (`spacelift-mqtt.{namespace}.svc.cluster.local`), which is only reachable from within the cluster. External workers require a publicly accessible domain.
