#!/bin/bash

# Generate secure secrets for the authentication service
# This script creates base64 encoded secrets for Kubernetes

echo "🔐 Generating secure secrets for auth service..."

# Generate a secure JWT secret (32 bytes = 256 bits)
JWT_SECRET=$(openssl rand -base64 32)
JWT_SECRET_B64=$(echo -n "$JWT_SECRET" | base64)

# Generate a secure PostgreSQL password
DB_PASSWORD=$(openssl rand -base64 16)
DB_PASSWORD_B64=$(echo -n "$DB_PASSWORD" | base64)

echo "✅ Generated secrets:"
echo "JWT_SECRET: $JWT_SECRET"
echo "DB_PASSWORD: $DB_PASSWORD"

# Create the JWT secret file
cat > k8s/jwt-secret.yaml << EOF
apiVersion: v1
kind: Secret
metadata:
  name: jwt-secret
type: Opaque
data:
  JWT_SECRET: $JWT_SECRET_B64
EOF

# Create the PostgreSQL secret file
cat > k8s/postgres-secret.yaml << EOF
apiVersion: v1
kind: Secret
metadata:
  name: postgres-secret
type: Opaque
data:
  POSTGRES_PASSWORD: $DB_PASSWORD_B64
EOF

echo "✅ Secret files created:"
echo "  - k8s/jwt-secret.yaml"
echo "  - k8s/postgres-secret.yaml"

echo ""
echo "⚠️  IMPORTANT: Keep these secrets secure and don't commit them to version control!"
echo "   Add k8s/*-secret.yaml to your .gitignore file" 