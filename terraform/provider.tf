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
  region = local.aws_region
}

provider "vault" {

address = "http://localhost"

}
