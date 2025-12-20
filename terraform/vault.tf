  

provider "vault" {
  # Configuration options
   address = "http://localhost:8200"
   token = "root"
}
data "vault_generic_secret" "billing_gardien"  {
        path = "secret/aws-billing-monitor"





