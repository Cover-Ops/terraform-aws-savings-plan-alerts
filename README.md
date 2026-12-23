# Savings Plans and RI alerts

A CoverOps Marketplace kit. A Savings Plan or Reserved Instance is paid every hour whether you use it or not, and spend it does not cover is paid at on-demand prices. AWS shows both numbers but tells nobody when they slip. This kit creates **AWS Budgets that email you when Savings Plans utilization falls below 90% or coverage below 70%**, and the same for Reserved Instances on the services you name. Terraform ≥ 1.6 or OpenTofu ≥ 1.6, AWS provider 6.x. Apache 2.0.

> Status: **v0.1.0, tested on 2026-12-11**: applied, re-planned with no changes and destroyed on a sandbox AWS account (ap-south-1), nothing left behind. Run `terraform plan` before you apply it to your account.

## What it creates

| Resource | Why | Cost |
|---|---|---|
| Budget: Savings Plans utilization, alert below 90% | You are paying for commitment you don't use | See below |
| Budget: Savings Plans coverage, alert below 70% | Eligible spend is running at on-demand prices | See below |
| Budgets: RI utilization and coverage per service in `ri_services` (optional) | The same for Reserved Instances | See below |
| Email alerts to `alert_emails` | Straight from AWS Budgets, no SNS needed | Free |

**Estimated monthly cost: ₹0–₹110** (estimate, at AWS list prices: an account's first two budgets are free, each further one is US$0.02 a day, about ₹52 a month). The defaults make two budgets; already using your two free budgets, they add about ₹105 a month.

## Mandatory tags
The budgets carry `Project`, `Environment`, `Owner`, `CostCentre`, `ManagedBy` and `Kit`.

## Before you apply
- Apply in the **payer (management) account** to see the whole organisation's commitments, or in a member account for its own.
- No Savings Plans yet? Coverage will be 0% and the coverage alert fires every period: wait until you buy one, or set `savings_plans = false`.
- With `savings_plans = false` and an empty `ri_services` the kit creates nothing; the plan says so.
- RI budgets need the service's Cost Explorer name exactly, e.g. `Amazon Relational Database Service`, `Amazon ElastiCache`, `Amazon OpenSearch Service`, `Amazon Elastic Compute Cloud - Compute`.

## Use

```hcl
module "savings_plan_alerts" {
  source = "github.com/Cover-Ops/terraform-aws-savings-plan-alerts?ref=v0.1.0"

  project      = "acme"
  environment  = "production"
  owner        = "platform@acme.example"
  alert_emails = ["platform@acme.example"]
}
```

Full example: [`examples/basic`](examples/basic).

## Inputs

| Name | Description | Default |
|---|---|---|
| `project` | Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens). | required |
| `environment` | Which environment this is: production, staging or development. | required |
| `owner` | Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag. | required |
| `cost_centre` | Cost centre or budget line for the CostCentre tag, e.g. engineering. | `engineering` |
| `alert_emails` | Who is emailed when utilization or coverage drops (1 to 10 addresses). | required |
| `savings_plans` | Create the Savings Plans utilization and coverage budgets. | `true` |
| `ri_services` | Services with Reserved Instances to watch, by their Cost Explorer name, e.g. ["Amazon Relational Database Service"]. [] adds no RI budgets. | `[]` |
| `utilization_threshold` | Email when utilization (how much of what you committed to is used) falls below this percent. | `90` |
| `coverage_threshold` | Email when coverage (how much of eligible spend the commitments cover) falls below this percent. | `70` |
| `time_unit` | Period the percentages are measured over: DAILY, MONTHLY, QUARTERLY or ANNUALLY. | `MONTHLY` |
| `extra_tags` | More tags to add to everything this kit creates. | `{}` |

## Outputs
`tags`, `budget_names`.

## Before you destroy
Destroy deletes the budgets and their alerts; your Savings Plans and RIs are untouched.

## Good to know
- Budgets data updates up to three times a day, so an alert can come a day after the drop.
- `terraform test` checks which budgets are created and their thresholds offline, with a mocked provider and no AWS account.
- Utilization below 100% usually means the workload shrank or moved region or family (EC2 Instance Savings Plans are tied to both). Coverage below the threshold is the signal to consider a further plan; check Cost Explorer's recommendations first.

## Support
Open an issue on GitHub. Want Coverops engineers to apply it for you? See the setup service on marketplace.coverops.dev.
