variable "cluster_terraform_id" {
  description = "Normally, the Terraform ID of your cluster used as a dependency to be there before provisioning (e.g. `civo_kubernetes_cluster.mycluster.id`), but can be any dependency you want provisioned before this module (e.g. another module output you'd like provisioned first)."
}
variable "environment_is_production" {
  description = "Is this the Production environment? Used to determine the Let's Encrypt environment for fetching TLS certificates.  Say 'no' here during testing so you don't hit their Production usage limits."
  default     = false
  type        = bool
}
variable "private_hostname" {
  description = "The internal hostname for your Drupal site on your private network, accessible via your VPN, e.g. 'drupal.example.dev'."
  type        = string
}
variable "public_hostname" {
  description = "Set this from your DNS record resource to ensure it exists before HTTPS certificate verification (e.g. `cloudflare_record.drupal_public_hostname.name`)"
  type        = string
}
variable "drupal_files_storage_class" {
  description = "The Kubernetes storage class to use for your Drupal file system, which should support ReadWriteMany (RWX) if you want multiple replicas (the default)."
  type        = string
  default     = "default"
}
variable "drupal_files_access_mode" {
  description = "ReadWriteMany (RWX) if you want multiple replicas (default).  Otherwise, ReadWriteOnce (RWO) is fine."
  type        = string
  default     = "ReadWriteMany"
}
variable "namespace" {
  description = "The name of the namespace where Drupal resources will get provisioned."
  type        = string
}
variable "namespace_labels" {
  description = "Labels applied to the Drupal namespace. The default enforces the 'baseline' Pod Security Standard and warns/audits at 'restricted' -- every pod this module creates satisfies 'baseline'. Set to {} to opt out, or supply your own labels, e.g. if you run additional privileged workloads in this namespace."
  type        = map(string)
  default = {
    "pod-security.kubernetes.io/enforce" = "baseline"
    "pod-security.kubernetes.io/warn"    = "restricted"
    "pod-security.kubernetes.io/audit"   = "restricted"
  }
}
variable "container_registry_credentials" {
  description = "The credentials used to access the container registry. See README for details."
}
variable "db_storage_class" {
  description = "The Kubernetes storage class to use for the database. RWO support is sufficient because each DB replica has its own storage; RWX isn't necessary."
  type        = string
  default     = "default"
}
variable "db_admin_password" {
  description = "The root password for the DB server."
  sensitive   = true
  type        = string
}
variable "db_password" {
  description = "The password for the Drupal application user that has access to the Drupal DB/schema."
  sensitive   = true
  type        = string
}
variable "hash_salt" {
  description = "Set this to something that's cryptographically secure (e.g. `openssl rand -base64 64`). See https://git.drupalcode.org/project/drupal/-/blob/11.x/sites/default/default.settings.php?ref_type=heads#L272 for more information."
  sensitive   = true
  type        = string
}
variable "drupal_container_image_url" {
  description = "Name and tag for the built Drupal image"
  type        = string
}
variable "trusted_ip_address_ranges" {
  description = "The IP addresses to trust with headers containing source IP addresses from end-user clients. If not included, the Drupal logs will contain the proxy IP address, which is not the true source. Provide your proxy IP addresses here."
  type        = list(string)
  default = [
    "192.168.1.0/24",
  ]
}
variable "technical_contact_email" {
  description = "Provided to Let's Encrypt for TLS certificate notifications. It may have other uses in the future."
  type        = string
}
variable "cron_key" {
  description = "The key part of the Cron URL you can find at /admin/config/system/cron, after the https://example.com/cron/"
  sensitive   = true
  type        = string
}
variable "firewall_id_annotation_key" {
  description = "Your cloud service provider's annotation key for setting the firewall ID"
  default     = "kubernetes.civo.com/firewall-id"
  type        = string
}
variable "firewall_id_annotation_value" {
  description = "Your preferred firewall's UUID to protect the site; required to prevent a new permissive firewall from being spun up"
  type        = string
}
variable "loadbalancer_algorithm_annotation_key" {
  description = "Your cloud service provider's annotation key for setting the load balancer algorithm"
  default     = "kubernetes.civo.com/loadbalancer-algorithm"
  type        = string
}
variable "loadbalancer_algorithm_annotation_value" {
  description = "The load balancer algorithm you'd like to use (e.g. round robin, least connections)"
  default     = "least_connections"
  type        = string
}
variable "drupal_files_volume_name" {
  description = "The Kubernetes volume name of the Drupal file system."
  type        = string
  default     = "drupal-files"
}
variable "drupal_root_directory" {
  description = "The web directory (or 'docroot') of the Drupal site code."
  type        = string
  default     = "/app/web"
}
variable "drupal_files_directory" {
  description = "The path to the Drupal file system from the Drupal root directory."
  type        = string
  default     = "sites/default/files"
}
variable "drupal_files_storage_size" {
  description = "The size of the Drupal file system."
  type        = string
  default     = "2Gi"
}
variable "drupal_files_pvc_name" {
  description = "The name of the Kubernetes persistent volume claim (PVC) for the Drupal file system."
  type        = string
  default     = "drupal-files-pvc"
}
variable "prometheus_release_name" {
  description = "The kube-prometheus-stack Helm release name. Prometheus only discovers ServiceMonitors labelled with it, so every monitor this module creates must carry it or its metrics are silently never scraped."
  type        = string
}
variable "mariadb_operator_chart_version" {
  description = "The Helm chart version for the MariaDB operator (one version drives both the operator and the CRDs chart). Minimum 25.10.x: the CR manifest targets the current CRD schema (serviceMonitor object, metrics.exporter.resources) and replication features (bootstrapFrom/recovery); older operators reject the apply. See https://artifacthub.io/packages/helm/mariadb-operator/mariadb-operator"
  type        = string
  default     = "26.6.0"
}
variable "mariadb_default_image_tag" {
  description = "Tag of the mariadb image the operator defaults new MariaDB resources to (the MariaDB resource here leaves spec.image to that default). Null uses the operator chart's own default, which can jump major versions between chart releases; pin a tag to keep rebuilt environments on the same server version as existing ones."
  type        = string
  default     = null
}
variable "mariadb_cpu_request" {
  description = "The minimum CPU requested by MariaDB pods."
  type        = string
  default     = "1"
}
variable "mariadb_memory_request" {
  description = "The minimum memory requested by MariaDB pods."
  type        = string
  default     = "1Gi"
}
variable "mariadb_cpu_limit" {
  description = "The maximum CPU limit of the MariaDB pods."
  type        = string
  default     = "2"
}
variable "mariadb_memory_limit" {
  description = "The maximum memory limit of MariaDB pods."
  type        = string
  default     = "2Gi"
}
variable "mariadb_metrics_cpu_request" {
  description = "The minimum CPU requested by the MariaDB metrics pod."
  type        = string
  default     = "50m"
}
variable "mariadb_metrics_memory_request" {
  description = "The minimum memory requested by the MariaDB metrics pod."
  type        = string
  default     = "128Mi"
}
variable "mariadb_metrics_cpu_limit" {
  description = "The maximum CPU limit of the MariaDB metrics pod."
  type        = string
  default     = "200m"
}
variable "mariadb_metrics_memory_limit" {
  description = "The maximum memory limit of the MariaDB metrics pod."
  type        = string
  default     = "256Mi"
}
variable "drupal_db_storage_size" {
  description = "The size of the Drupal database."
  type        = string
  default     = "40Gi"
}
variable "db_port" {
  description = "The port number for the database."
  type        = number
  default     = 3306
}
variable "drupal_secret_collection_name" {
  description = "The name of the Kubernetes secret for holding Drupal configuration secrets."
  type        = string
  default     = "drupal-secrets"
}
variable "db_username" {
  description = "The name of the Drupal application's user that accesses its DB schema on the DB server."
  type        = string
  default     = "drupal"
}
variable "db_schema" {
  description = "The name of Drupal's DB schema/database within the DB server."
  type        = string
  default     = "drupal"
}
variable "mariadb_number_of_replicas" {
  description = "Total number of database replicas. 3+ is recommended."
  type        = number
  default     = 3
}
variable "mariadb_anti_affinity_enabled" {
  description = "Require every database pod to run on a different node (spec.affinity.antiAffinityEnabled), so that losing or draining one node takes down at most one of them. It is a hard scheduling rule: the cluster needs at least as many schedulable nodes as mariadb_number_of_replicas, or the surplus pods stay Pending. Changing it alters the pod template, so the operator restarts the database pods one at a time (replicas first, then the primary after a switchover)."
  type        = bool
  default     = false
}
variable "mariadb_auto_failover_delay" {
  description = "How long the operator waits before promoting a new primary after a primary liveness failure. A non-zero value lets a transient blip recover before a failover, which would otherwise strand the primary's last un-replicated commit and crash-loop it under GTID strict mode."
  type        = string
  default     = "30s"
}
variable "mariadb_replica_gtid" {
  description = "GTID mode replicas use to decide where to resume when connecting to a primary (spec.replication.replica.gtid): CurrentPos or SlavePos. Null leaves it to the operator's default (CurrentPos). SlavePos is recommended: CurrentPos also counts a replica's own local writes, so a replica holding a stray self-originated transaction (e.g. after an ungraceful failover) can silently skip primary transactions when it reconnects (https://github.com/mariadb-operator/mariadb-operator/issues/1669). The operator sets gtid_slave_pos explicitly when bootstrapping replicas and demoting primaries, so SlavePos gives up nothing in exchange."
  type        = string
  default     = null

  validation {
    condition     = var.mariadb_replica_gtid == null || contains(["CurrentPos", "SlavePos"], var.mariadb_replica_gtid)
    error_message = "Must be \"CurrentPos\", \"SlavePos\", or null."
  }
}
variable "mariadb_replica_bootstrap_name" {
  description = "Name of the PhysicalBackup template the operator uses to seed and recover replicas. Referenced by both the PhysicalBackup object and the MariaDB CR's spec.replication.replica.bootstrapFrom."
  type        = string
  default     = "mariadb-replica-bootstrap"
}
variable "mariadb_physicalbackup_source" {
  description = "Which node the operator takes the replica recovery/scale-out backup from (maps to the PhysicalBackup's spec.target). 'Replica' (operator default) uses only a ready replica and stalls if all replicas are down; 'PreferReplica' prefers a ready replica but falls back to the primary, so recovery self-heals even when every replica is down. Requires operator >= 25.10.3."
  type        = string
  default     = "PreferReplica"
}
variable "drupal_replicas" {
  description = "Number of Drupal pod replicas"
  type        = number
  default     = 2
}
variable "drupal_max_surge" {
  description = "Rolling-update maxSurge for the Drupal Deployment. Integer or percentage string (e.g. \"1\" or \"25%\")."
  type        = string
  default     = "1"
}
variable "drupal_max_unavailable" {
  description = "Rolling-update maxUnavailable for the Drupal Deployment. Integer or percentage string (e.g. \"0\" or \"25%\")."
  type        = string
  default     = "0"
}
variable "drupal_readiness_probe_path" {
  description = "HTTP path the Drupal readiness and startup probes hit. Should return 200 once the app can actually serve traffic. Pick a DB-touching, uncached path if you want the probe to also verify DB connectivity."
  type        = string
  default     = "/"
}
variable "drupal_readiness_probe_initial_delay_seconds" {
  description = "Seconds to wait after the container starts before the first readiness probe."
  type        = number
  default     = 5
}
variable "drupal_readiness_probe_period_seconds" {
  description = "How often (in seconds) to run the readiness probe."
  type        = number
  default     = 5
}
variable "drupal_readiness_probe_timeout_seconds" {
  description = "Seconds before a readiness probe attempt times out."
  type        = number
  default     = 3
}
variable "drupal_readiness_probe_failure_threshold" {
  description = "Number of consecutive readiness failures before the pod is marked NotReady."
  type        = number
  default     = 3
}
variable "drupal_startup_probe_period_seconds" {
  description = "How often (in seconds) to run the startup probe. Multiplied by drupal_startup_probe_failure_threshold gives the maximum boot window."
  type        = number
  default     = 5
}
variable "drupal_startup_probe_failure_threshold" {
  description = "Max consecutive startup probe failures before the pod is killed. Default of 24 * 5s period = 2 minutes to boot."
  type        = number
  default     = 24
}
variable "drupal_cpu_request" {
  description = "The minimum CPU requested by each of the Drupal pods."
  type        = string
  default     = "250m"
}
variable "drupal_memmory_request" {
  description = "The minimum memory requested by each of the Drupal pods."
  type        = string
  default     = "1Gi"
}
variable "drupal_cpu_limit" {
  description = "The maximum CPU limit of the Drupal pods."
  type        = string
  default     = "500m"
}
variable "drupal_memory_limit" {
  description = "The maximum memory limit of the Drupal pods."
  type        = string
  default     = "2Gi"
}
variable "kubernetes_drupal_service_name" {
  description = "The name of the Kubernetes service that provides Drupal Web access."
  type        = string
  default     = "drupal-service"
}
variable "http_port" {
  description = "The HTTP port number to provide the Drupal service."
  type        = number
  default     = 80
}
variable "https_port" {
  description = "The HTTPS port number to provide the Drupal service."
  type        = number
  default     = 443
}
variable "letsencrypt_staging_environment_name" {
  description = "The name & ID of Let's Encrypt's Staging environment for handling TLS certificates."
  type        = string
  default     = "staging"
}
variable "letsencrypt_production_environment_name" {
  description = "The name & ID of Let's Encrypt's Production environment for handling TLS certificates."
  type        = string
  default     = "production"
}
variable "cron_curl_image" {
  description = "Container image to use for curl when running Cron jobs. Must have curl as its entrypoint, taking curl options as container args."
  type        = string
  default     = "curlimages/curl:8.23.0"
}
variable "drupal_automount_kubernetes_service_account_token" {
  description = "Whether to mount a Kubernetes API token into the Drupal pods. Drupal itself never calls the Kubernetes API, so the default removes the token to keep a compromised pod from holding a cluster identity; enable only if your Drupal genuinely talks to the API."
  type        = bool
  default     = false
}
variable "drupal_container_capabilities" {
  description = "Linux capabilities retained by the Drupal container after dropping ALL. The default is the minimal set the webdevops/php-nginx image needs: its root-owned supervisor/nginx/php-fpm masters spawn workers as unprivileged users (SETUID, SETGID), manage file ownership at init (CHOWN, DAC_OVERRIDE, FOWNER), bind port 80 (NET_BIND_SERVICE), and signal children (KILL). Adjust for other images."
  type        = list(string)
  default     = ["CHOWN", "DAC_OVERRIDE", "FOWNER", "KILL", "SETGID", "SETUID", "NET_BIND_SERVICE"]
}
variable "drupal_seccomp_profile_type" {
  description = "Seccomp profile applied to the Drupal and cron pods. Set to 'Unconfined' only to diagnose obscure permission errors or for images needing syscalls the runtime's default profile blocks."
  type        = string
  default     = "RuntimeDefault"
}
variable "cron_job_interval" {
  description = "Every number of minutes that cron will run"
  type        = number
  default     = 60
}
variable "envoy_gateway_helm_chart_version" {
  description = "See https://artifacthub.io/packages/helm/envoy-gateway/gateway-helm"
  type        = string
  default     = "1.6.1"
}
variable "gateway_name" {
  type    = string
  default = "drupal-gateway"
}
variable "cert_manager_helm_chart_version" {
  description = "See https://artifacthub.io/packages/helm/cert-manager/cert-manager"
  type        = string
  default     = "1.17.2"
}
variable "vpn_range" {
  description = "VPN CIDR range for admin access to site"
  type        = string
  default     = "100.64.0.0/10"
}
variable "client_ip_preservation_annotation_key" {
  description = "Cloud-provider-specific annotation key for preserving client IP addresses"
  type        = string
  default     = "kubernetes.civo.com/loadbalancer-enable-proxy-protocol"
}
variable "client_ip_preservation_annotation_value" {
  description = "Cloud-provider-specific annotation value for preserving client IP addresses"
  type        = string
  default     = "send-proxy-v2"
}
variable "drupal_config_overrides" {
  description = "Drupal config & settings overrides; see https://docs.platform.sh/development/variables.html#implementation-example for examples."
  type        = map(string)
  sensitive   = true
  default     = {}
}
variable "drupal_files_pv_dependency" {
  description = "A dependency required before the PVC gets set up. Using the ID of the k8s resource is simplest as long as it's the full path, which will create the dependency (e.g. an output from another module that's defined by `helm_release.longhorn.id`)."
  type        = string
  default     = null
}
variable "additional_internal_only_drupal_paths" {
  description = "Additional Drupal site paths that should only be accessible on the private network, on top of the always-blocked /admin and installer scripts. Each entry is a Gateway API path match: type is \"PathPrefix\", \"Exact\" or \"RegularExpression\" (RE2, matched against the full request path), e.g. { type = \"RegularExpression\", value = \"^/user/[0-9]+/cancel.*$\" } to keep account-cancellation pages off the public site. Set to [] to disable. (Replaces the former additional_internal_only_drupal_path string variable.)"
  type = list(object({
    type  = string
    value = string
  }))
  default = [
    {
      type  = "PathPrefix"
      value = "/jsonapi"
    },
  ]
}
variable "drupal_public_route_name" {
  description = "The Kubernetes resource name of the public HTTPS route"
  type        = string
  default     = "drupal-public"
}
variable "drupal_public_admin_route_name_to_deny" {
  description = "The Kubernetes resource name of the public HTTPS route with admin paths to block"
  type        = string
  default     = "drupal-public-admin-route-to-deny"
}

variable "extra_public_hostnames" {
  description = "Additional public hostnames the gateway serves alongside public_hostname, each on its own HTTPS listener with its own TLS secret (e.g. the previous production domain during a cutover transition). The listener's allowedRoutes is left unset (cluster default: same namespace)."
  type = list(object({
    listener_name   = string
    hostname        = string
    tls_secret_name = string
  }))
  default = []
}

variable "cert_manager_cloudflare_dns01_enabled" {
  description = "Switch the Let's Encrypt ClusterIssuers to cert-manager's DNS-01 ACME solver via Cloudflare instead of the gateway HTTP-01 route, which keeps issuance working when the zone is proxied (orange-clouded) and decouples it from gateway health. Must be a plan-known value (a literal or variable, not derived from a resource attribute), and cert_manager_cloudflare_dns01_api_token must be set when true."
  type        = bool
  default     = false
}

variable "cert_manager_cloudflare_dns01_api_token" {
  description = "Cloudflare API token (Zone:DNS:Edit on the zone) for the DNS-01 solver; used only when cert_manager_cloudflare_dns01_enabled is true. May be an apply-time value, such as a token minted by the Cloudflare provider in the calling configuration."
  type        = string
  sensitive   = true
  default     = null
}
