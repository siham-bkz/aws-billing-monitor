# Updated locals.tf for KV v2
locals {
  # Note: .data.data for KV v2!
  email_alert = try(
    data.vault_kv_secret_v2.billing_config.data.data["email_alert"],
    "boukhobza.siham22@gmail.com"  # Fallback
  )
  
  billing_threshold = try(
    tonumber(data.vault_kv_secret_v2.billing_config.data.data["billing_threshold"]),
    50  # Fallback
  )
  
  aws_region = try(
    data.vault_kv_secret_v2.billing_config.data.data["aws_region"],
    "us-east-1"  # Fallback
  )
  
  
  )
  sns_topic_name = try(
    data.vault_kv_secret_v2.billing_config.data.data["sns_topic_name"],
    "siham-alert-topic" # Fallback
  )
}
