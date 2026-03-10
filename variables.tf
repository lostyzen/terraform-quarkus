variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = "eu-west-1"
}

variable "cluster_name" {
  description = "Name of the EKS cluster to deploy on"
  type        = string
  default     = "sandbox-istio-eks"
}

variable "app_namespace" {
  description = "Kubernetes namespace for the application"
  type        = string
  default     = "rt-application"
}

variable "app_name" {
  description = "Application name"
  type        = string
  default     = "quarkus-demo"
}

variable "container_image" {
  description = "Container image for the Quarkus application"
  type        = string
  default     = "ghcr.io/lostyzen/quarkus-demo-basic-api:latest"
}

variable "replicas" {
  description = "Number of application replicas"
  type        = number
  default     = 2
}

variable "istio_gateway" {
  description = "Istio Gateway to attach the VirtualService to (namespace/name)"
  type        = string
  default     = "istio-system/main-gateway"
}
