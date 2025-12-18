terraform {
  required_providers {
    aws = {
      source = "hashicorp/aws"
      version = "6.23.0"
    }
     vault = {                                                                                                                 source = "hashicorp/vault"                                                                                              version = "5.6.0"                                                                                                     }         
  }
}

provider "aws" {
  region = "us-east-1"
}

provider "vault" {                                                                                                        # Configuration options                                                                                                  address = "http://localhost:8200"                                                                                       token = "root"                                                                                                       }                                                                                                                          
