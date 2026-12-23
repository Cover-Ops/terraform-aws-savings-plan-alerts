variable "project" {
  description = "Short name of the product or company, used in names and the Project tag (lowercase, digits, hyphens)."
  type        = string
  validation {
    condition     = can(regex("^[a-z][a-z0-9-]{1,30}$", var.project))
    error_message = "Use 2-31 characters: lowercase letters, digits and hyphens, starting with a letter."
  }
}

variable "environment" {
  description = "Which environment this is: production, staging or development."
  type        = string
  validation {
    condition     = contains(["production", "staging", "development"], var.environment)
    error_message = "Use production, staging or development."
  }
}

variable "owner" {
  description = "Who answers for spend on what this kit manages: a team or a person's email. Goes in the Owner tag."
  type        = string
}

variable "cost_centre" {
  description = "Cost centre or budget line for the CostCentre tag, e.g. engineering."
  type        = string
  default     = "engineering"
}

variable "alert_emails" {
  description = "Who is emailed when utilization or coverage drops (1 to 10 addresses)."
  type        = list(string)
  validation {
    condition     = length(var.alert_emails) >= 1 && length(var.alert_emails) <= 10
    error_message = "Give 1 to 10 email addresses."
  }
  validation {
    condition     = alltrue([for e in var.alert_emails : can(regex("^[^@[:space:],]+@[^@[:space:],]+\\.[^@[:space:],]+$", e))])
    error_message = "Each entry must be one email address. AWS accepts a malformed address and then nobody is told when utilization drops."
  }
}

variable "savings_plans" {
  description = "Create the Savings Plans utilization and coverage budgets."
  type        = bool
  default     = true
}

variable "ri_services" {
  description = "Services with Reserved Instances to watch, by their Cost Explorer name, e.g. [\"Amazon Relational Database Service\"]. [] adds no RI budgets."
  type        = list(string)
  default     = []
}

variable "utilization_threshold" {
  description = "Email when utilization (how much of what you committed to is used) falls below this percent."
  type        = number
  default     = 90
  validation {
    condition     = var.utilization_threshold > 0 && var.utilization_threshold <= 100
    error_message = "Use 1 to 100."
  }
}

variable "coverage_threshold" {
  description = "Email when coverage (how much of eligible spend the commitments cover) falls below this percent."
  type        = number
  default     = 70
  validation {
    condition     = var.coverage_threshold > 0 && var.coverage_threshold <= 100
    error_message = "Use 1 to 100."
  }
}

variable "time_unit" {
  description = "Period the percentages are measured over: DAILY, MONTHLY, QUARTERLY or ANNUALLY."
  type        = string
  default     = "MONTHLY"
  validation {
    condition     = contains(["DAILY", "MONTHLY", "QUARTERLY", "ANNUALLY"], var.time_unit)
    error_message = "Use DAILY, MONTHLY, QUARTERLY or ANNUALLY."
  }
}

variable "extra_tags" {
  description = "More tags to add to everything this kit creates."
  type        = map(string)
  default     = {}
}
