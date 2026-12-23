# Offline check of which budgets are created and with what thresholds: terraform test.
# Plan only, with a mocked provider, so it needs no AWS account.
# Needs Terraform 1.7+ for mock_provider; the module itself still works on 1.6.

mock_provider "aws" {}

variables {
  project      = "acme"
  environment  = "production"
  owner        = "platform@acme.example"
  alert_emails = ["platform@acme.example"]
}

run "defaults_watch_savings_plans_only" {
  command = plan

  assert {
    condition     = toset(keys(aws_budgets_budget.this)) == toset(["sp-utilization", "sp-coverage"])
    error_message = "The defaults must create exactly the two Savings Plans budgets."
  }

  assert {
    condition     = one(aws_budgets_budget.this["sp-utilization"].notification).threshold == 90
    error_message = "Utilization must alert below 90% by default."
  }

  assert {
    condition     = one(aws_budgets_budget.this["sp-coverage"].notification).threshold == 70
    error_message = "Coverage must alert below 70% by default."
  }

  assert {
    condition     = alltrue([for b in aws_budgets_budget.this : one(b.notification).comparison_operator == "LESS_THAN"])
    error_message = "These budgets alert when a percentage falls, not when it rises."
  }

  assert {
    condition     = length(aws_budgets_budget.this["sp-utilization"].cost_filter) == 0
    error_message = "A Savings Plans budget covers every service and must carry no cost filter."
  }
}

run "each_ri_service_gets_its_own_pair" {
  command = plan

  variables {
    ri_services = ["Amazon Relational Database Service", "Amazon ElastiCache"]
  }

  assert {
    condition = toset(keys(aws_budgets_budget.this)) == toset([
      "sp-utilization", "sp-coverage",
      "ri-utilization-amazon-relational-database-service", "ri-coverage-amazon-relational-database-service",
      "ri-utilization-amazon-elasticache", "ri-coverage-amazon-elasticache",
    ])
    error_message = "Each RI service must get a utilization and a coverage budget, keyed by its sanitised name."
  }

  # An RI budget AWS accepts must name exactly one service.
  assert {
    condition     = join(",", one(aws_budgets_budget.this["ri-coverage-amazon-elasticache"].cost_filter).values) == "Amazon ElastiCache"
    error_message = "An RI budget must filter on its own service."
  }
}

run "nothing_asked_for_means_nothing_created" {
  command = plan

  variables {
    savings_plans = false
    ri_services   = []
  }

  assert {
    condition     = length(aws_budgets_budget.this) == 0
    error_message = "With both switches off no budget should be created."
  }

  # And the plan must say so rather than quietly succeeding.
  expect_failures = [check.something_is_watched]
}

run "a_malformed_address_is_refused" {
  command = plan

  variables {
    alert_emails = ["platform at acme.example"]
  }

  expect_failures = [var.alert_emails]
}
