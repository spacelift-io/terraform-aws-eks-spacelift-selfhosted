module "spacelift_eks_selfhosted" {
  source = "../../"

  aws_region         = "us-east-1"
  server_domain      = "spacelift.example.com"
  rds_engine_version = "18.6"

  # The domain workers outside the cluster use to reach the MQTT broker.
  mqtt_broker_domain = "mqtt.spacelift.example.com"
}
