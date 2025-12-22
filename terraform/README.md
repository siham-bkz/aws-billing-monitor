🏗️ AWS Billing Monitor - Complete Command Reference
## For Interview Preparation & Daily Reference

## 📋 Quick Navigation
1. [Vault Server Setup](#1-vault-server-setup)
2. [Secret Management](#2-secret-management)  
3. [AppRole Authentication](#3-approle-authentication)
4. [Policy Management](#4-policy-management)
5. [Terraform Integration](#5-terraform-integration)
6. [Testing & Validation](#6-testing--validation)
7. [Troubleshooting](#7-troubleshooting)
8. [Interview Questions](#8-interview-questions)


---

## 1. Vault Server Setup

### Start Vault Development Server
```bash
# Docker (Recommended)
docker run -d \
  --name vault-learning \
  -p 8200:8200 \
  -p 8201:8201 \
  hashicorp/vault:latest \
  server -dev -dev-root-token-id="root"

# OR Direct (if installed)
vault server -dev -dev-root-token-id="root"

Environment Configuration
bash

# Set Vault address and token
export VAULT_ADDR='http://localhost:8200'
export VAULT_TOKEN='root'

# Verify connection
vault status
# Expected: Sealed: false, Initialized: true

2. Secret Management
Create/Update Secrets (KV v2)
bash

# Store billing configuration
vault kv put secret/aws-billing-monitor \
  email_alert="your-email@example.com" \
  billing_threshold="50" \
  aws_region="us-east-1" \
  sns_topic_name="billing-alerts"

# View secrets
vault kv get secret/aws-billing-monitor

# View specific field
vault kv get -field=email_alert secret/aws-billing-monitor

# List all secrets
vault kv list secret/

Delete/Destroy Secrets
bash

# Soft delete (can undelete in KV v2)
vault kv delete secret/aws-billing-monitor

# Hard destroy (permanent)
vault kv destroy -versions=1 secret/aws-billing-monitor

# Undelete (KV v2 only)
vault kv undelete -versions=1 secret/aws-billing-monitor

3. AppRole Authentication
Enable AppRole Auth Method
bash

vault auth enable approle

Create AppRole Role
bash

vault write auth/approle/role/terraform-billing \
  token_policies="terraform-billing" \
  token_ttl="1h" \
  token_max_ttl="2h" \
  secret_id_ttl="24h" \
  secret_id_num_uses=100 \
  token_num_uses=50 \
  bind_secret_id=true

Get AppRole Credentials
bash

# Get RoleID (static identifier)
vault read -field=role_id auth/approle/role/terraform-billing/role-id

# Get SecretID (dynamic credential)  
vault write -f -field=secret_id auth/approle/role/terraform-billing/secret-id

# Note: Path uses hyphen (role-id), field uses underscore (role_id)

Inspect AppRole Configuration
bash

# View role details
vault read auth/approle/role/terraform-billing

# List all AppRole roles
vault list auth/approle/role

4. Policy Management
Create Policy File (Policy-as-Code)
bash

# Create policies directory
mkdir -p policies

# Create policy file
cat > policies/terraform-billing.hcl << 'POLICY'
path "secret/data/aws-billing-monitor" {
  capabilities = ["read"]
}

path "secret/metadata/aws-billing-monitor" {
  capabilities = ["list", "read"]
}

path "auth/token/lookup-self" {
  capabilities = ["read"]
}

path "auth/token/renew-self" {
  capabilities = ["update"]
}
POLICY

Load and Manage Policies
bash

# Write policy to Vault
vault policy write terraform-billing policies/terraform-billing.hcl

# Read policy
vault policy read terraform-billing

# List all policies
vault policy list

# Delete policy
vault policy delete terraform-billing

5. Terraform Integration
Environment Setup for Terraform
bash

# Method 1: Direct export (CI/CD)
export TF_VAR_vault_role_id=$(vault read -field=role_id auth/approle/role/terraform-billing/role-id)
export TF_VAR_vault_secret_id=$(vault write -f -field=secret_id auth/approle/role/terraform-billing/secret-id)

# Method 2: terraform.tfvars (Development)
cat > terraform.tfvars << 'TFVARS'
vault_role_id = "your-role-id"
vault_secret_id = "your-secret-id"
TFVARS

Terraform Provider Configuration
hcl

# provider.tf
provider "vault" {
  address = "http://localhost:8200"
  
  auth_login {
    path = "auth/approle/login"
    
    parameters = {
      role_id   = var.vault_role_id
      secret_id = var.vault_secret_id
    }
  }
}

Terraform Commands
bash

# Initialize
terraform init

# Validate syntax
terraform validate

# Plan deployment
terraform plan

# Apply changes
terraform apply

# Apply automatically
terraform apply -auto-approve

# Destroy everything
terraform destroy

6. Testing & Validation
Test AppRole Authentication
bash

# Manual login test
curl -s --request POST \
  --data '{"role_id":"ROLE_ID","secret_id":"SECRET_ID"}' \
  http://localhost:8200/v1/auth/approle/login | jq .

# Create test token
TEST_TOKEN=$(vault token create -policy=terraform-billing -format=json | jq -r '.auth.client_token')

# Test secret access
VAULT_TOKEN=$TEST_TOKEN vault kv get secret/aws-billing-monitor

# Test token permissions
VAULT_TOKEN=$TEST_TOKEN vault token lookup

Test Terraform Integration
bash

# Quick test script
cat > test-integration.sh << 'SCRIPT'
#!/bin/bash
echo "Testing Vault-Terraform Integration..."
export TF_VAR_vault_role_id=$(vault read -field=role_id auth/approle/role/terraform-billing/role-id)
export TF_VAR_vault_secret_id=$(vault write -f -field=secret_id auth/approle/role/terraform-billing/secret-id)

terraform plan 2>&1 | grep -q "data.vault_kv_secret_v2.billing_config: Read complete"
if [ $? -eq 0 ]; then
  echo "✅ Integration successful!"
else
  echo "❌ Integration failed"
fi
SCRIPT
chmod +x test-integration.sh
./test-integration.sh

7. Troubleshooting
Common Issues & Solutions
Issue: "permission denied"
bash

# Check token policies
vault token lookup | grep policies

# Test capabilities
vault token capabilities secret/data/aws-billing-monitor

# Verify policy is attached to AppRole
vault read auth/approle/role/terraform-billing | grep token_policies

Issue: "InvalidClientTokenId"
bash

# Token expired - renew if possible
vault token renew

# Or get new credentials
export TF_VAR_vault_role_id=$(vault read -field=role_id ...)
export TF_VAR_vault_secret_id=$(vault write -f -field=secret_id ...)

Issue: Vault not responding
bash

# Check if Vault is running
docker ps | grep vault
# OR
ps aux | grep vault

# Check connectivity
curl -s $VAULT_ADDR/v1/sys/health | jq .

Issue: Terraform can't read secrets
bash

# Step-by-step debugging:
# 1. Test AppRole login directly
curl -s --request POST \
  --data "{\"role_id\":\"$TF_VAR_vault_role_id\",\"secret_id\":\"$TF_VAR_vault_secret_id\"}" \
  http://localhost:8200/v1/auth/approle/login | jq '.auth.policies'

# 2. Test token manually
TOKEN=$(curl -s --request POST \
  --data "{\"role_id\":\"$TF_VAR_vault_role_id\",\"secret_id\":\"$TF_VAR_vault_secret_id\"}" \
  http://localhost:8200/v1/auth/approle/login | jq -r '.auth.client_token')

VAULT_TOKEN=$TOKEN vault kv get secret/aws-billing-monitor

# 3. Check Terraform provider version
grep -A2 "vault" provider.tf

8. Interview Questions & Answers
Technical Questions:

Q1: Why use AppRole instead of direct tokens?

    "AppRole provides automated token lifecycle management. It separates role configuration (static RoleID) from authentication (dynamic SecretID), allows for short-lived tokens with automatic rotation, and provides audit trails. This follows the principle of least privilege and enhances security."

Q2: What's the difference between KV v1 and KV v2?

    "KV v2 adds versioning, metadata tracking, and soft delete capabilities. Secrets are stored at secret/data/path instead of secret/path, and you access them with .data.data["key"] in Terraform. This provides better audit trails and disaster recovery options."

Q3: How do you secure Terraform with Vault?

    "I use environment variables (TF_VAR_*) to inject Vault credentials, ensuring no secrets are hardcoded. Terraform authenticates via AppRole to get short-lived tokens, and policies grant only necessary read access to specific secret paths."

Q4: What does -f flag do in vault write -f?

    "The -f flag means 'force' or 'use defaults'. It tells Vault to execute the command without requiring additional parameters. For example, vault write -f auth/approle/role/name/secret-id generates a SecretID using default settings."

Q5: Why policy-as-code in .hcl files?

    "Storing policies in .hcl files allows version control, code review, and consistent deployment across environments. It follows Infrastructure as Code principles, making security policies reproducible and auditable."

Architecture Questions:

Q6: Describe your 3-layer configuration system

    "The systems three fallback layers: 1) HashiCorp Vault for production secrets, 2) Terraform variables for development overrides, and 3) Hardcoded defaults for emergency availability. This ensures resilience - if Vault is unavailable, the system continues working with fallback values."

Q7: How do you handle token expiration during deployments?

    "Tokens have 1-hour TTL with renewal capability. Terraform can self-renew tokens using the auth/token/renew-self policy. For long operations, I configure appropriate token_max_ttl in AppRole to allow sufficient renewal time."

Q8: What security principles did you implement?

    "Least privilege (read-only access), short-lived credentials (1-hour tokens), separation of duties (AppRole vs root token), audit logging, and defense in depth with multiple authentication validation points."

DevOps Process Questions:

Q9: How would you deploy this in production?

    "I'd use CI/CD pipelines that inject Vault credentials as environment variables. The pipeline would: 1) Authenticate to Vault, 2) Get temporary credentials, 3) Run Terraform plan/apply, 4) Rotate credentials post-deployment. All secrets would remain outside version control."

Q10: How do you monitor this system?

    "I'd monitor: Vault authentication success rates, token usage patterns, secret access frequency, and Terraform deployment status. Alerts would trigger on authentication failures or unexpected secret access patterns."





📚 Quick Reference Cheat Sheet
Vault Authentication Flow:
text

Terraform → (RoleID + SecretID) → AppRole → Token → Read Secrets

Key Environment Variables:
bash

VAULT_ADDR="http://localhost:8200"
VAULT_TOKEN="root"  # Initial setup only
TF_VAR_vault_role_id="..."    # For Terraform
TF_VAR_vault_secret_id="..."  # For Terraform

Critical Paths:

    Secrets: secret/data/aws-billing-monitor

    AppRole: auth/approle/role/terraform-billing

    Policies: sys/policy/terraform-billing

Common Patterns:
bash

# Get clean value for scripts
vault read -field=name path/to/thing

# Generate without parameters
vault write -f path/to/generate

# Debug authentication
VAULT_TOKEN=xxx vault token lookup
