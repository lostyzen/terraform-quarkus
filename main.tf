################################################################################
# Quarkus Demo Application — Deployment on EKS with Istio
################################################################################
# Prerequisites:
#   - EKS cluster deployed with terraform-istio
#   - Istio mesh configured (PeerAuthentication, Gateway, etc.)
#   - Container image built and pushed to registry
################################################################################

locals {
  labels = {
    app     = var.app_name
    version = "v1"
  }
}

################################################################################
# Kubernetes Deployment
################################################################################

resource "kubernetes_deployment" "quarkus_demo" {
  metadata {
    name      = var.app_name
    namespace = var.app_namespace
    labels    = local.labels
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = local.labels
    }

    template {
      metadata {
        labels = local.labels
      }

      spec {
        container {
          name  = var.app_name
          image = var.container_image

          port {
            container_port = 8080
            name           = "http"
            protocol       = "TCP"
          }

          env {
            # Override H2 to in-memory mode for Kubernetes
            name  = "QUARKUS_DATASOURCE_JDBC_URL"
            value = "jdbc:h2:mem:quarkus-demo;DB_CLOSE_DELAY=-1"
          }

          env {
            # Disable P6Spy driver in K8s (not needed for demo)
            name  = "QUARKUS_DATASOURCE_JDBC_DRIVER"
            value = "org.h2.Driver"
          }

          env {
            name  = "QUARKUS_HTTP_HOST"
            value = "0.0.0.0"
          }

          resources {
            requests = {
              cpu    = "100m"
              memory = "256Mi"
            }
            limits = {
              cpu    = "500m"
              memory = "512Mi"
            }
          }

          liveness_probe {
            http_get {
              path = "/q/health/live"
              port = 8080
            }
            initial_delay_seconds = 15
            period_seconds        = 10
          }

          readiness_probe {
            http_get {
              path = "/q/health/ready"
              port = 8080
            }
            initial_delay_seconds = 10
            period_seconds        = 5
          }
        }
      }
    }
  }
}

################################################################################
# Kubernetes Service
################################################################################

resource "kubernetes_service" "quarkus_demo" {
  metadata {
    name      = var.app_name
    namespace = var.app_namespace
    labels    = local.labels
  }

  spec {
    type = "ClusterIP"

    port {
      port        = 80
      target_port = 8080
      protocol    = "TCP"
      name        = "http"
    }

    selector = local.labels
  }
}

################################################################################
# Istio VirtualService
################################################################################

resource "kubectl_manifest" "virtualservice" {
  yaml_body = yamlencode({
    apiVersion = "networking.istio.io/v1"
    kind       = "VirtualService"
    metadata = {
      name      = var.app_name
      namespace = var.app_namespace
    }
    spec = {
      hosts    = ["*"]
      gateways = [var.istio_gateway]
      http = [{
        match = [{
          uri = { prefix = "/api" }
        }, {
          uri = { prefix = "/q" }
        }]
        route = [{
          destination = {
            host = "${var.app_name}.${var.app_namespace}.svc.cluster.local"
            port = { number = 80 }
          }
          weight = 100
        }]
      }]
    }
  })
}

################################################################################
# Istio AuthorizationPolicy
################################################################################

resource "kubectl_manifest" "authz_policy" {
  yaml_body = yamlencode({
    apiVersion = "security.istio.io/v1"
    kind       = "AuthorizationPolicy"
    metadata = {
      name      = "allow-ingress-to-${var.app_name}"
      namespace = var.app_namespace
    }
    spec = {
      action = "ALLOW"
      selector = {
        matchLabels = { app = var.app_name }
      }
      rules = [{
        from = [{
          source = { namespaces = ["istio-system"] }
        }]
        to = [{
          operation = {
            methods = ["GET", "POST", "PUT", "DELETE", "OPTIONS", "HEAD", "PATCH"]
          }
        }]
      }]
    }
  })
}
