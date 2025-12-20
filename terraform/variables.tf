# variables.tf - Layer 2 fallbacks
variable "email_alert" {
  description = "Email for alerts (override via .tfvars or env)"
  type        = string
  default     = null  # ← No default, encourages using Vault
  sensitive   = true
}

variable "billing_threshold" {
  description = "Billing threshold in USD"
  type        = number
  default     = null  # ← No default, must come from Vault or .tfvars
}

variable "aws_region" {
  description = "AWS region"
  type        = string
  default     = null
}

variable "sns_topic_name" {
  description = "SNS topic name"
  type        = string
  default     = null
}
