
data "vault_kv_secret_v2" "billing_config"  {
        mount = "secret"
        name = "aws-billing-monitor"
 }




