// Enforces TLS 1.2+ on the HTTPS Gateway listener.
resource "google_compute_ssl_policy" "this" {
  count = var.enable_https ? 1 : 0

  // App modules lock the google provider, often to a version without post_quantum_key_exchange.
  // They do not lock google-beta, so this works regardless of the app module version.
  provider = google-beta

  name                      = local.resource_name
  min_tls_version           = "TLS_1_2"
  profile                   = "RESTRICTED"
  post_quantum_key_exchange = var.post_quantum_key_exchange == "" ? null : var.post_quantum_key_exchange
}

resource "kubernetes_manifest" "gateway_policy" {
  count = var.enable_https ? 1 : 0

  manifest = {
    apiVersion = "networking.gke.io/v1"
    kind       = "GCPGatewayPolicy"

    metadata = {
      name      = local.resource_name
      namespace = local.kubernetes_namespace
      labels    = local.labels
    }

    spec = {
      default = {
        sslPolicy = google_compute_ssl_policy.this[0].name
      }

      targetRef = {
        group = "gateway.networking.k8s.io"
        kind  = "Gateway"
        name  = local.resource_name
      }
    }
  }
}
