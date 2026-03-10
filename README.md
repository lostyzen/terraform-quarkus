# terraform-quarkus

Terraform module to deploy the [quarkus-demo-basic-api](https://github.com/lostyzen/quarkus-demo-basic-api) application on an EKS cluster with Istio service mesh.

> Companion repository for the blog article: [Istio Service Mesh sur EKS : mTLS et Zero Trust en production](https://lostyzen.github.io/posts/istio-service-mesh-eks/)

## Prerequisites

- EKS cluster deployed with [terraform-istio](https://github.com/lostyzen/terraform-istio)
- Istio mesh configured (PeerAuthentication STRICT, Gateway, etc.)
- kubectl configured for the cluster
- Container image available (see [Build the image](#build-the-image) below)

## What gets deployed

- **Deployment**: Quarkus application with Istio sidecar injection (2/2 containers)
- **Service**: ClusterIP on port 80 → 8080
- **VirtualService**: Routes `/api/*` and `/q/*` through the Istio Gateway
- **AuthorizationPolicy**: Allows traffic from IngressGateway only (Zero Trust)

## Build the image

The Quarkus application must be built and pushed to a container registry before deploying.

```bash
# Clone the application
git clone https://github.com/lostyzen/quarkus-demo-basic-api.git
cd quarkus-demo-basic-api

# Build the JAR
./mvnw package -DskipTests

# Build and push Docker image to GitHub Container Registry
docker build -f src/main/docker/Dockerfile.jvm -t ghcr.io/lostyzen/quarkus-demo-basic-api:latest .
docker push ghcr.io/lostyzen/quarkus-demo-basic-api:latest
```

## Deploy

```bash
terraform init
terraform plan
terraform apply
```

## Verify

```bash
# Check pods have Istio sidecar (2/2 READY)
kubectl get pods -n rt-application -l app=quarkus-demo

# Check mTLS status
istioctl x describe pod <POD_NAME> -n rt-application

# Test API via ALB
curl -sk https://<ALB_DNS>/api/messages

# Swagger UI
curl -sk https://<ALB_DNS>/q/swagger-ui
```

## API Endpoints

| Method | Path | Description |
|--------|------|-------------|
| POST | `/api/messages` | Create a message |
| GET | `/api/messages` | List all messages |
| GET | `/api/messages/status/{status}` | Filter by status |
| PUT | `/api/messages/{id}` | Update a message |
| POST | `/api/messages/{id}/publish` | Publish a message |
| DELETE | `/api/messages/{id}` | Delete a message |
| GET | `/q/health` | Health check |
| GET | `/q/swagger-ui` | Swagger UI |

## Related

- [terraform-istio](https://github.com/lostyzen/terraform-istio) — EKS cluster with Istio mTLS
- [quarkus-demo-basic-api](https://github.com/lostyzen/quarkus-demo-basic-api) — Application source code
- [Blog article](https://lostyzen.github.io/posts/istio-service-mesh-eks/) — Full walkthrough

## License

MIT
