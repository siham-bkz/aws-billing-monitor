terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.23.0"
    }
     vault= {
      source = "hashicorp/vault"
      version = "5.6.0"
     }                                                                                                             
                                                                                                                                                                                                                
  }
}


provider "aws" {
  region = "us-east-1"
}

provider "vault" {

  address = "http://localhost:8200"
   auth_login {
     path = "auth/approle/login"
       parameters = {
         role_id = var.vault_role_id
         secret_id = var.vault_secret_id

}


}
}






