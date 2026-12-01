terraform {
  required_version = ">= 1.6"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }
  }
}

provider "aws" {
  region = var.region
}

variable "project" {
  description = "Name prefix for resources"
  type        = string
  default     = "vuln-api"
}

variable "region" {
  description = "AWS region"
  type        = string
  default     = "us-east-1"
}
