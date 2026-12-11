# Acme has a Compute Savings Plan and RDS reserved instances: email when either is under-used or under-covering.
locals {
  project     = "acme"
  environment = "production"
  owner       = "platform@acme.example"
}

provider "aws" {
  region = "ap-south-1"

  default_tags {
    tags = {
      Project     = local.project
      Environment = local.environment
      Owner       = local.owner
      CostCentre  = "engineering"
      ManagedBy   = "terraform"
    }
  }
}

module "savings_plan_alerts" {
  source = "../.."
  # After publishing: source = "github.com/Cover-Ops/terraform-aws-savings-plan-alerts?ref=v0.1.0"

  project      = local.project
  environment  = local.environment
  owner        = local.owner
  alert_emails = [local.owner]
  ri_services  = ["Amazon Relational Database Service"]
}
