# ============================================
# terraform-billing.hcl
# Least Privilege Policy for AWS Billing Monitor
# ============================================

# Read billing configuration secrets
path "secret/data/aws-billing-monitor" {
  capabilities = ["read"]
}

# List available secrets (for discovery/debugging)
path "secret/metadata/aws-billing-monitor" {
  capabilities = ["list"]
}

# Read metadata (created time, versions)
path "secret/metadata/aws-billing-monitor" {
  capabilities = ["read"]
}

# Allow token self-inspection (required for Terraform)
path "auth/token/lookup-self" {
  capabilities = ["read"]
}

# Allow token renewal (Terraform may need this)
path "auth/token/renew-self" {
  capabilities = ["update"]
}

