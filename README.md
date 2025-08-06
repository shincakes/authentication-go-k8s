# Authentication Service with PostgreSQL and Kubernetes

A secure, production-ready authentication microservice built with Go, featuring user registration, login, JWT token generation, and PostgreSQL backend. Deployable to Kubernetes with proper secret management.

## 🚀 Features

- **Secure Authentication**: User registration and login with bcrypt password hashing
- **JWT Token Management**: 15-minute expiry tokens with secure signing
- **PostgreSQL Backend**: Persistent user data storage with connection pooling
- **Kubernetes Ready**: Complete manifests for local deployment (Minikube/Kind)
- **Security First**: No hardcoded secrets, proper secret management
- **Health Checks**: Built-in health monitoring and database connectivity checks
- **Production Ready**: Non-root containers, proper error handling, CORS support

## 📋 Prerequisites

- Go 1.21+
- Docker Desktop
- Kubernetes cluster (Minikube, Kind, or Docker Desktop Kubernetes)
- kubectl CLI tool

## 🔐 Security Setup

**IMPORTANT**: This service requires secure secrets to be generated before deployment.

### Generate Secure Secrets

#### Option 1: Using the provided script (Linux/Mac)
```bash
chmod +x scripts/generate-secrets.sh
./scripts/generate-secrets.sh
```

#### Option 2: Using PowerShell (Windows)
```powershell
.\scripts\generate-secrets.ps1
```

#### Option 3: Manual generation
```bash
# Generate JWT secret
echo -n "$(openssl rand -base64 32)" | base64

# Generate PostgreSQL password
echo -n "$(openssl rand -base64 16)" | base64
```

## 🏗️ Local Development

### 1. Clone and Setup
```bash
git clone <repository-url>
cd auth-with-go-k8s
go mod download
```

### 2. Generate Secrets
```bash
# Run the secret generation script
./scripts/generate-secrets.sh
```

### 3. Start PostgreSQL
```bash
docker run --name postgres-auth \
  -e POSTGRES_DB=auth_service \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=<your-generated-password> \
  -p 5432:5432 \
  -d postgres:15-alpine
```

### 4. Set Environment Variables
```bash
export DB_HOST=localhost
export DB_PORT=5432
export DB_USER=postgres
export DB_PASSWORD=<your-generated-password>
export DB_NAME=auth_service
export JWT_SECRET=<your-generated-jwt-secret>
```

### 5. Run the Service
```bash
go run main.go
```

### 6. Test the API
```bash
# Health check
curl http://localhost:8080/health

# Register a user
curl -X POST http://localhost:8080/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'

# Login
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"test@example.com","password":"password123"}'
```

## 🐳 Docker Deployment

### 1. Build the Image
```bash
docker build -t auth-service:latest .
```

### 2. Start PostgreSQL
```bash
docker run --name postgres-auth \
  -e POSTGRES_DB=auth_service \
  -e POSTGRES_USER=postgres \
  -e POSTGRES_PASSWORD=<your-generated-password> \
  -p 5432:5432 \
  -d postgres:15-alpine
```

### 3. Run the Service
```bash
docker run -p 8080:8080 \
  -e DB_HOST=host.docker.internal \
  -e DB_PORT=5432 \
  -e DB_USER=postgres \
  -e DB_PASSWORD=<your-generated-password> \
  -e DB_NAME=auth_service \
  -e JWT_SECRET=<your-generated-jwt-secret> \
  auth-service:latest
```

## ☸️ Kubernetes Deployment

### 1. Start Kubernetes Cluster
```bash
# Using Minikube
minikube start --driver=docker

# Or using Kind
kind create cluster
```

### 2. Generate Secrets
```bash
./scripts/generate-secrets.sh
```

### 3. Build and Load Image
```bash
docker build -t auth-service:latest .
minikube image load auth-service:latest
```

### 4. Deploy to Kubernetes
```bash
# Deploy PostgreSQL components
kubectl apply -f k8s/postgres-config.yaml
kubectl apply -f k8s/postgres-secret.yaml
kubectl apply -f k8s/postgres-init-script.yaml
kubectl apply -f k8s/postgres-pvc.yaml
kubectl apply -f k8s/postgres-deployment.yaml
kubectl apply -f k8s/postgres-service.yaml

# Wait for PostgreSQL to be ready
kubectl wait --for=condition=ready pod -l app=postgres --timeout=300s

# Deploy auth service
kubectl apply -f k8s/jwt-secret.yaml
kubectl apply -f k8s/deployment.yaml
kubectl apply -f k8s/service.yaml
kubectl apply -f k8s/auth-service-nodeport.yaml
```

### 5. Access the Service
```bash
# Port forward to access locally
kubectl port-forward service/auth-service 8080:80

# Or get the NodePort URL
minikube service auth-service-nodeport --url
```

### 6. Test the Deployment
```bash
# Health check
curl http://localhost:8080/health

# Register a user
curl -X POST http://localhost:8080/auth/register \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"password123"}'

# Login
curl -X POST http://localhost:8080/auth/login \
  -H "Content-Type: application/json" \
  -d '{"email":"user@example.com","password":"password123"}'
```

## 📊 API Endpoints

### Health Check
```
GET /health
```
Returns service health status and database connectivity.

### User Registration
```
POST /auth/register
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

### User Login
```
POST /auth/login
Content-Type: application/json

{
  "email": "user@example.com",
  "password": "password123"
}
```

## 🗄️ Database Schema

The service automatically creates the following table:

```sql
CREATE TABLE users (
    id UUID PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE NOT NULL
);

CREATE INDEX idx_users_email ON users(email);
```

## ⚙️ Configuration

### Environment Variables

| Variable | Description | Required | Default |
|----------|-------------|----------|---------|
| `JWT_SECRET` | Secret key for JWT token signing | ✅ | None |
| `DB_HOST` | PostgreSQL host | ❌ | localhost |
| `DB_PORT` | PostgreSQL port | ❌ | 5432 |
| `DB_USER` | PostgreSQL username | ❌ | postgres |
| `DB_PASSWORD` | PostgreSQL password | ✅ | None |
| `DB_NAME` | PostgreSQL database name | ❌ | auth_service |

### Kubernetes Configuration

- **ConfigMaps**: Database configuration
- **Secrets**: JWT signing key and database credentials
- **PersistentVolumeClaim**: PostgreSQL data storage
- **Services**: Internal and external access
- **Deployments**: Application and database with health checks

## 🔒 Security Features

- **No Hardcoded Secrets**: All secrets are externalized
- **Secure Password Hashing**: bcrypt with default cost
- **JWT Token Security**: 15-minute expiry with secure signing
- **Database Security**: Connection pooling and prepared statements
- **Container Security**: Non-root user, minimal attack surface
- **Kubernetes Secrets**: Proper secret management
- **CORS Support**: Configurable cross-origin requests

## 📁 Project Structure

```
auth-with-go-k8s/
├── main.go                 # Application entry point
├── go.mod                  # Go module dependencies
├── Dockerfile              # Multi-stage Docker build
├── .dockerignore           # Docker ignore patterns
├── .gitignore              # Git ignore patterns (includes secrets)
├── handlers/
│   └── auth.go            # HTTP handlers for auth endpoints
├── models/
│   └── user.go            # Data models
├── utils/
│   ├── database.go        # PostgreSQL database utilities
│   ├── jwt.go            # JWT token utilities
│   └── password.go       # bcrypt password utilities
├── k8s/                   # Kubernetes manifests
│   ├── deployment.yaml
│   ├── service.yaml
│   ├── postgres-*.yaml
│   ├── jwt-secret.yaml    # Generated (not committed)
│   └── postgres-secret.yaml # Generated (not committed)
├── scripts/               # Secret generation scripts
│   ├── generate-secrets.sh
│   └── generate-secrets.ps1
└── README.md              # This file
```

## 🚨 Security Best Practices

### Production Deployment

1. **Generate Strong Secrets**: Use the provided scripts to generate cryptographically secure secrets
2. **Rotate Secrets Regularly**: Implement secret rotation policies
3. **Use External Secret Management**: Consider HashiCorp Vault or cloud secret managers
4. **Enable TLS**: Use HTTPS in production
5. **Network Policies**: Implement Kubernetes network policies
6. **RBAC**: Configure proper role-based access control
7. **Monitoring**: Set up logging and monitoring
8. **Backup Strategy**: Implement database backup procedures

### Development Security

- Never commit secret files to version control
- Use different secrets for each environment
- Regularly update dependencies
- Run security scans on container images
- Use secrets management tools for local development

## 🔧 Troubleshooting

### Common Issues

1. **Service won't start**: Check that all required environment variables are set
2. **Database connection failed**: Verify PostgreSQL is running and credentials are correct
3. **Kubernetes deployment fails**: Check that secrets are properly generated and applied
4. **Port conflicts**: Ensure port 8080 is available or change the port

### Debug Commands

```bash
# Check pod status
kubectl get pods

# View logs
kubectl logs -l app=auth-service
kubectl logs -l app=postgres

# Check secrets
kubectl get secrets
kubectl describe secret jwt-secret

# Test database connectivity
kubectl exec -it <postgres-pod> -- psql -U postgres -d auth_service
```

## 📈 Monitoring and Health Checks

The service includes built-in health checks:

- **Liveness Probe**: Ensures the service is running
- **Readiness Probe**: Ensures the service is ready to handle requests
- **Health Endpoint**: `/health` returns service and database status

## 🤝 Contributing

1. Fork the repository
2. Create a feature branch
3. Make your changes
4. Ensure no secrets are committed
5. Submit a pull request

## 📄 License

This project is licensed under the MIT License - see the LICENSE file for details. 