# Updated locals.tf for KV v2
locals {
  # Note: .data.data for KV v2!
  email_alert = try(
    data.vault_kv_secret_v2.billing_config.data.data["email_alert"],     # Fallback 0  vault
    var.email_alert,                                                     # Fakkback 1 from var 
    "boukhobza.siham22@gmail.com"                                        # Fallback 2  emergency for sys up
  )
  
  billing_threshold = try(
    tonumber(data.vault_kv_secret_v2.billing_config.data.data["billing_threshold"]),  # Fallback 0  vault
    var.billing_threshold,                                                            # Fakkback 1 from var
    50                                                                                # Fallback 2  emergency for sys up 
  )
  
  aws_region = try(
    data.vault_kv_secret_v2.billing_config.data.data["aws_region"],          # Fallback 0  vault   
    var.aws_region,                                                          # Fakkback 1 from var
    "us-east-1"                                                              # Fallback 2  emergency for sys up
  )
  
  
  )
  sns_topic_name = try(
    data.vault_kv_secret_v2.billing_config.data.data["sns_topic_name"],      # Fallback 0  vault
    var.sns_topic_name,                                                      # Fallback 1 from variables
    "siham-alert-topic"                                                      # Fallback 2 emergency
  )
}
