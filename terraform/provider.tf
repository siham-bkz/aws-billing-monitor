terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.23.0"
    }
     vault= {
      source = "hashicorp/vault"
      version = "3.25.0"
     }                                                                                                             
                                                                                                                                                                                                                
  }
}


provider "aws" {
  region = "us-east-1"
}

provider "vault" {

address = "http://localhost:8200"

}
