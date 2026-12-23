# CoverOps Marketplace kit: Savings Plans and Reserved Instance alerts.
# A commitment you don't use is money paid for nothing; on-demand spend a commitment could cover is
# money overpaid. AWS Budgets emails you when Savings Plans (and optionally RI) utilization or
# coverage falls below the thresholds you set. Apache 2.0.

locals {
  tags = merge(var.extra_tags, {
    Project     = var.project
    Environment = var.environment
    Owner       = var.owner
    CostCentre  = var.cost_centre
    ManagedBy   = "terraform"
    Kit         = "coverops/aws-savings-plan-alerts"
  })
  name = "${var.project}-${var.environment}"

  budgets = merge(
    var.savings_plans ? {
      sp-utilization = { type = "SAVINGS_PLANS_UTILIZATION", threshold = var.utilization_threshold, service = null }
      sp-coverage    = { type = "SAVINGS_PLANS_COVERAGE", threshold = var.coverage_threshold, service = null }
    } : {},
    # RI budgets must name one service.
    { for s in var.ri_services : "ri-utilization-${lower(replace(s, "/[^A-Za-z0-9]+/", "-"))}" => { type = "RI_UTILIZATION", threshold = var.utilization_threshold, service = s } },
    { for s in var.ri_services : "ri-coverage-${lower(replace(s, "/[^A-Za-z0-9]+/", "-"))}" => { type = "RI_COVERAGE", threshold = var.coverage_threshold, service = s } },
  )
}

# savings_plans = false with an empty ri_services creates nothing at all, which is easy not to notice.
check "something_is_watched" {
  assert {
    condition     = length(local.budgets) > 0
    error_message = "No budgets: savings_plans is false and ri_services is empty, so this kit watches nothing."
  }
}

resource "aws_budgets_budget" "this" {
  for_each     = local.budgets
  name         = substr("${local.name}-${each.key}", 0, 100)
  budget_type  = each.value.type
  limit_amount = "100"
  limit_unit   = "PERCENTAGE"
  time_unit    = var.time_unit

  # The only cost types AWS accepts for utilization and coverage budgets.
  cost_types {
    include_credit             = false
    include_discount           = false
    include_other_subscription = false
    include_recurring          = false
    include_refund             = false
    include_subscription       = true
    include_support            = false
    include_tax                = false
    include_upfront            = false
    use_blended                = false
  }

  dynamic "cost_filter" {
    for_each = each.value.service == null ? [] : [each.value.service]
    content {
      name   = "Service"
      values = [cost_filter.value]
    }
  }

  notification {
    comparison_operator        = "LESS_THAN"
    threshold                  = each.value.threshold
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = var.alert_emails
  }

  tags = local.tags
}
