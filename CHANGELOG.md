# Changelog

Semantic versions. Every release lists its sandbox test result.

## Unreleased
- `alert_emails` entries must look like email addresses. AWS Budgets accepts a malformed subscriber and then simply never tells anyone, which is the one failure this kit exists to prevent.
- `savings_plans = false` with an empty `ri_services` creates no budgets at all. The plan now warns instead of quietly succeeding.
- New `terraform test` file: which budgets are created, their thresholds, the RI cost filter and the email check, in plan mode against a mocked provider.
- No change to what is created.
- Sandbox test: **not run yet** (the resources are unchanged; `terraform test` passes offline).

## 0.1.0 (2026-12-05)
- First release: AWS Budgets for Savings Plans utilization (alert below 90%) and coverage (below 70%), and optionally the same for Reserved Instances per service, with email alerts.
- Sandbox test: **not run yet**.
