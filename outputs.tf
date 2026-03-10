output "app_name" {
  description = "Application name"
  value       = var.app_name
}

output "app_namespace" {
  description = "Application namespace"
  value       = var.app_namespace
}

output "service_url" {
  description = "Internal service URL"
  value       = "${var.app_name}.${var.app_namespace}.svc.cluster.local"
}

output "verify_commands" {
  description = "Commands to verify the deployment"
  value       = <<-EOT
    # Check pods (expect 2/2 READY with Istio sidecar)
    kubectl get pods -n ${var.app_namespace} -l app=${var.app_name}

    # Check mTLS status
    istioctl x describe pod $(kubectl get pod -n ${var.app_namespace} -l app=${var.app_name} -o name | head -1 | cut -d/ -f2) -n ${var.app_namespace}

    # Test API via IngressGateway
    curl -sk https://<ALB_DNS>/api/messages

    # Swagger UI
    curl -sk https://<ALB_DNS>/q/swagger-ui
  EOT
}
