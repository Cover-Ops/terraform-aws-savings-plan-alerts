output "tags" {
  description = "The mandatory tags. Pass them to your provider's default_tags so everything you build carries them."
  value       = local.tags
}

output "budget_names" {
  description = "The utilization and coverage budgets, in Billing → Budgets."
  value       = [for b in aws_budgets_budget.this : b.name]
}
