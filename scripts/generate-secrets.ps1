# Generate secure secrets for the authentication service
# This script creates base64 encoded secrets for Kubernetes

Write-Host "🔐 Generating secure secrets for auth service..." -ForegroundColor Green

# Generate a secure JWT secret (32 bytes = 256 bits)
$JWT_SECRET = [System.Convert]::ToBase64String([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(32))
$JWT_SECRET_B64 = [System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($JWT_SECRET))

# Generate a secure PostgreSQL password
$DB_PASSWORD = [System.Convert]::ToBase64String([System.Security.Cryptography.RandomNumberGenerator]::GetBytes(16))
$DB_PASSWORD_B64 = [System.Convert]::ToBase64String([System.Text.Encoding]::UTF8.GetBytes($DB_PASSWORD))

Write-Host "✅ Generated secrets:" -ForegroundColor Green
Write-Host "JWT_SECRET: $JWT_SECRET" -ForegroundColor Yellow
Write-Host "DB_PASSWORD: $DB_PASSWORD" -ForegroundColor Yellow

# Create the JWT secret file
$jwtSecretContent = @"
apiVersion: v1
kind: Secret
metadata:
  name: jwt-secret
type: Opaque
data:
  JWT_SECRET: $JWT_SECRET_B64
"@

$jwtSecretContent | Out-File -FilePath "k8s/jwt-secret.yaml" -Encoding UTF8

# Create the PostgreSQL secret file
$postgresSecretContent = @"
apiVersion: v1
kind: Secret
metadata:
  name: postgres-secret
type: Opaque
data:
  POSTGRES_PASSWORD: $DB_PASSWORD_B64
"@

$postgresSecretContent | Out-File -FilePath "k8s/postgres-secret.yaml" -Encoding UTF8

Write-Host "✅ Secret files created:" -ForegroundColor Green
Write-Host "  - k8s/jwt-secret.yaml" -ForegroundColor Cyan
Write-Host "  - k8s/postgres-secret.yaml" -ForegroundColor Cyan

Write-Host ""
Write-Host "⚠️  IMPORTANT: Keep these secrets secure and don't commit them to version control!" -ForegroundColor Red
Write-Host "   Add k8s/*-secret.yaml to your .gitignore file" -ForegroundColor Red 